<?php

namespace App\Services\Deals;

use App\Enums\DealKind;
use App\Enums\DealParty;
use App\Enums\DealStatus;
use App\Enums\DealType;
use App\Enums\DeliveryMethod;
use App\Enums\DisputeReason;
use App\Enums\DisputeStatus;
use App\Enums\ItemStatus;
use App\Enums\PaymentMethod;
use App\Events\DealUpdated;
use App\Exceptions\ApiException;
use App\Models\Deal;
use App\Models\Dispute;
use App\Models\Item;
use App\Models\Payment;
use App\Models\User;
use App\Notifications\DealActivity;
use App\Services\Chat\ChatService;
use App\Services\Money\PaymentService;
use App\Services\Settings\AppSettings;
use App\Support\Realtime\Realtime;
use BackedEnum;
use Carbon\CarbonInterface;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * The deal state machine. Every transition locks the rows it changes, records an event,
 * posts a card in the chat and tells the other member.
 */
class DealService
{
    public function __construct(
        private ChatService $chat,
        private AppSettings $settings,
        private PaymentService $payments,
    ) {}

    /**
     * Starts a purchase, offer, exchange or free-item request.
     *
     * @param  array{kind: string, amount_minor?: int|null, offered_item_ids?: list<string>, top_up_minor?: int|null, top_up_payer?: string|null, message?: string|null}  $data
     */
    public function open(User $buyer, Item $item, array $data): Deal
    {
        $kind = DealKind::from($data['kind']);
        $this->assertCanDeal($buyer, $item);
        $this->assertKindAllowed($item, $kind);

        $deal = DB::transaction(function () use ($buyer, $item, $kind, $data): Deal {
            $item = Item::query()->lockForUpdate()->findOrFail($item->id);
            if ($item->status !== ItemStatus::Active) {
                throw new ApiException(409, __('messages.deals.item_unavailable'), 'item_unavailable');
            }

            $alreadyOpen = Deal::query()->where('item_id', $item->id)->where('buyer_id', $buyer->id)
                ->whereIn('status', DealStatus::values(DealStatus::open()))->exists();
            if ($alreadyOpen) {
                throw new ApiException(409, __('messages.deals.already_open'), 'deal_already_open');
            }

            $terms = $this->terms($buyer, $item, $kind, $data);
            $conversation = $this->chat->conversationFor($item, $buyer);

            $deal = Deal::query()->create([
                'conversation_id' => $conversation->id,
                'item_id' => $item->id,
                'buyer_id' => $buyer->id,
                'seller_id' => $item->user_id,
                'kind' => $kind,
                'status' => DealStatus::Pending,
                'amount_minor' => $terms['amount_minor'],
                'top_up_minor' => $terms['top_up_minor'],
                'top_up_payer' => $terms['top_up_payer'],
                'currency' => $item->currency,
                'message' => filled($data['message'] ?? null) ? trim((string) $data['message']) : null,
                'turn_user_id' => $item->user_id,
                'expires_at' => $this->expiry(),
            ]);
            $deal->offeredItems()->sync($terms['offered']->pluck('id'));
            $this->record($deal, $buyer, 'opened', $terms);

            return $deal;
        });

        return $this->announce($deal, $buyer, 'offer_received');
    }

    /**
     * Changes the terms and hands the turn to the other member.
     *
     * @param  array{amount_minor?: int|null, offered_item_ids?: list<string>, top_up_minor?: int|null, top_up_payer?: string|null}  $data
     */
    public function counter(User $actor, Deal $deal, array $data): Deal
    {
        $deal = DB::transaction(function () use ($actor, $deal, $data): Deal {
            $deal = $this->lockedForTurn($actor, $deal);
            if (! $deal->kind->canCounter()) {
                throw new ApiException(422, __('messages.deals.cannot_counter'), 'cannot_counter');
            }

            $terms = $this->terms($deal->buyer, $deal->item, $deal->kind, [
                'amount_minor' => $data['amount_minor'] ?? $deal->amount_minor,
                'offered_item_ids' => $data['offered_item_ids'] ?? $deal->offeredItems()->pluck('ulid')->all(),
                'top_up_minor' => array_key_exists('top_up_minor', $data) ? $data['top_up_minor'] : $deal->top_up_minor,
                'top_up_payer' => array_key_exists('top_up_payer', $data) ? $data['top_up_payer'] : $deal->top_up_payer?->value,
            ]);

            $this->trackResponseTime($actor, $deal);
            $deal->forceFill([
                'status' => DealStatus::Countered,
                'amount_minor' => $terms['amount_minor'],
                'top_up_minor' => $terms['top_up_minor'],
                'top_up_payer' => $terms['top_up_payer'],
                'turn_user_id' => $deal->otherPartyId($actor),
                'expires_at' => $this->expiry(),
            ])->save();
            $deal->offeredItems()->sync($terms['offered']->pluck('id'));
            $this->record($deal, $actor, 'countered', $terms);

            return $deal;
        });

        return $this->announce($deal, $actor, 'countered');
    }

    /**
     * Agrees to the current terms: every item involved is reserved and other offers on them close.
     */
    public function accept(User $actor, Deal $deal): Deal
    {
        $closed = collect();
        $deal = DB::transaction(function () use ($actor, $deal, &$closed): Deal {
            $deal = $this->lockedForTurn($actor, $deal);
            $items = Item::query()->whereIn('id', [$deal->item_id, ...$deal->offeredItems()->pluck('items.id')])
                ->lockForUpdate()->get();

            if ($items->contains(fn (Item $item): bool => $item->status !== ItemStatus::Active)) {
                throw new ApiException(409, __('messages.deals.item_unavailable'), 'item_unavailable');
            }

            Item::query()->whereIn('id', $items->pluck('id'))->update(['status' => ItemStatus::Reserved->value]);
            $this->trackResponseTime($actor, $deal);
            $deal->forceFill([
                'status' => DealStatus::Accepted,
                'accepted_at' => now(),
                'turn_user_id' => null,
                'expires_at' => null,
            ])->save();
            $deal->conversation->forceFill(['contact_unlocked_at' => now()])->save();
            $this->record($deal, $actor, 'accepted');
            $closed = $this->closeCompeting($deal, $items->pluck('id'));

            return $deal;
        });

        foreach ($closed as $other) {
            $this->announce($other, null, 'unavailable');
        }

        return $this->announce($deal, $actor, 'accepted');
    }

    /**
     * Ends a negotiation without a deal.
     */
    public function decline(User $actor, Deal $deal): Deal
    {
        $deal = DB::transaction(function () use ($actor, $deal): Deal {
            $deal = $this->lockedForTurn($actor, $deal);
            $this->trackResponseTime($actor, $deal);
            $deal->forceFill(['status' => DealStatus::Declined, 'turn_user_id' => null, 'expires_at' => null])->save();
            $this->record($deal, $actor, 'declined');

            return $deal;
        });

        return $this->announce($deal, $actor, 'declined');
    }

    /**
     * The buyer may withdraw while negotiating; either member may cancel an agreed deal
     * before it completes, which puts the items back on sale.
     */
    public function cancel(User $actor, Deal $deal, ?string $reason): Deal
    {
        $deal = DB::transaction(function () use ($actor, $deal, $reason): Deal {
            $deal = $this->locked($actor, $deal);
            $negotiating = in_array($deal->status, DealStatus::negotiating(), true);
            $allowed = ($negotiating && $deal->buyer_id === $actor->id)
                || (in_array($deal->status, DealStatus::inProgress(), true) && $deal->status !== DealStatus::Disputed);
            if (! $allowed) {
                throw new ApiException(409, __('messages.deals.not_allowed_now'), 'invalid_transition');
            }

            if (! $negotiating) {
                // Held money goes back to the payer first; if the gateway refuses, nothing changes.
                $held = $this->payments->heldPayment($deal);
                if ($held !== null) {
                    $this->payments->refund($held, null, $reason, $actor);
                }
                $this->payments->abandonPending($deal);
                $this->releaseItems($deal);
            }

            $deal->forceFill([
                'status' => DealStatus::Cancelled,
                'cancelled_at' => now(),
                'cancelled_by' => $actor->id,
                'cancel_reason' => $reason,
                'turn_user_id' => null,
                'expires_at' => null,
            ])->save();
            $this->record($deal, $actor, 'cancelled', ['reason' => $reason]);

            return $deal;
        });

        return $this->announce($deal, $actor, 'cancelled');
    }

    /**
     * The buyer picks how the item changes hands (and how to pay, when money is involved).
     */
    public function arrange(User $actor, Deal $deal, DeliveryMethod $delivery, ?PaymentMethod $payment, ?string $note): Deal
    {
        $deal = DB::transaction(function () use ($actor, $deal, $delivery, $payment, $note): Deal {
            $deal = $this->locked($actor, $deal);
            $arrangeable = [DealStatus::Accepted, DealStatus::AwaitingPayment, DealStatus::Scheduled];
            if ($deal->buyer_id !== $actor->id || ! in_array($deal->status, $arrangeable, true)) {
                throw new ApiException(409, __('messages.deals.not_allowed_now'), 'invalid_transition');
            }
            $alreadyPaid = $this->payments->heldPayment($deal) !== null;

            $item = $deal->item;
            $supported = $delivery === DeliveryMethod::Meetup ? $item->delivery_meetup : $item->delivery_shipping;
            if (! $supported) {
                throw ValidationException::withMessages(['delivery_method' => __('messages.deals.delivery_unsupported')]);
            }

            $needsPayment = ($deal->amount_minor ?? 0) > 0 || ($deal->top_up_minor ?? 0) > 0;
            if ($alreadyPaid) {
                // Paid money stays in escrow; only the handover details can change.
                $payment = PaymentMethod::InApp;
            } else {
                $payment = $needsPayment ? $this->checkPayment($payment, $delivery, $item) : null;
                if ($payment !== PaymentMethod::InApp) {
                    $this->payments->abandonPending($deal);
                }
            }

            $deal->forceFill([
                'status' => $payment === PaymentMethod::InApp && ! $alreadyPaid ? DealStatus::AwaitingPayment : DealStatus::Scheduled,
                'delivery_method' => $delivery,
                'payment_method' => $payment,
                'arrangement_note' => filled($note) ? trim((string) $note) : null,
            ])->save();
            $this->record($deal, $actor, 'scheduled', ['delivery_method' => $delivery, 'payment_method' => $payment]);

            return $deal;
        });

        return $this->announce($deal, $actor, 'scheduled');
    }

    /**
     * The seller sent the item.
     */
    public function markShipped(User $actor, Deal $deal): Deal
    {
        $deal = DB::transaction(function () use ($actor, $deal): Deal {
            $deal = $this->locked($actor, $deal);
            $allowed = $deal->seller_id === $actor->id
                && $deal->status === DealStatus::Scheduled
                && $deal->delivery_method === DeliveryMethod::Shipping;
            if (! $allowed) {
                throw new ApiException(409, __('messages.deals.not_allowed_now'), 'invalid_transition');
            }

            $deal->forceFill(['status' => DealStatus::Shipped, 'shipped_at' => now()])->save();
            $this->record($deal, $actor, 'shipped');

            return $deal;
        });

        return $this->announce($deal, $actor, 'shipped');
    }

    /**
     * "I received the item". A sale or gift completes when the buyer confirms;
     * an exchange when both have (or after the auto-confirm period).
     */
    public function confirmReceived(User $actor, Deal $deal): Deal
    {
        $completed = false;
        $deal = DB::transaction(function () use ($actor, $deal, &$completed): Deal {
            $deal = $this->locked($actor, $deal);
            $party = $deal->partyOf($actor);
            $allowed = in_array($deal->status, [DealStatus::Scheduled, DealStatus::Shipped], true)
                && ($party === DealParty::Buyer || $deal->kind === DealKind::Exchange);
            if (! $allowed) {
                throw new ApiException(409, __('messages.deals.not_allowed_now'), 'invalid_transition');
            }

            $column = $party === DealParty::Buyer ? 'buyer_received_at' : 'seller_received_at';
            if ($deal->{$column} === null) {
                $deal->forceFill([$column => now()])->save();
                $this->record($deal, $actor, 'received');
            }

            $done = $deal->kind !== DealKind::Exchange
                || ($deal->buyer_received_at !== null && $deal->seller_received_at !== null);
            if ($done) {
                $this->complete($deal, $actor);
                $completed = true;
            }

            return $deal;
        });

        return $this->announce($deal, $actor, $completed ? 'completed' : 'received', notifyBoth: $completed);
    }

    /**
     * Closes negotiations nobody answered in time. Run by the scheduler.
     */
    public function expireStale(): int
    {
        $count = 0;
        Deal::query()->whereIn('status', DealStatus::values(DealStatus::negotiating()))
            ->where('expires_at', '<', now())
            ->chunkById(100, function (Collection $deals) use (&$count): void {
                foreach ($deals as $deal) {
                    $expired = DB::transaction(function () use ($deal): bool {
                        $fresh = Deal::query()->lockForUpdate()->find($deal->id);
                        if ($fresh === null || ! in_array($fresh->status, DealStatus::negotiating(), true) || $fresh->expires_at?->isFuture()) {
                            return false;
                        }
                        $fresh->forceFill(['status' => DealStatus::Expired, 'turn_user_id' => null])->save();
                        $this->record($fresh, null, 'expired');

                        return true;
                    });
                    if ($expired) {
                        $count++;
                        $this->announce($deal->refresh(), null, 'expired');
                    }
                }
            });

        return $count;
    }

    /**
     * Completes exchanges one side confirmed long enough ago with no dispute.
     */
    public function autoConfirm(): int
    {
        $cutoff = now()->subHours((int) config('fitwear.deals.auto_confirm_hours'));
        $count = 0;

        Deal::query()->where('kind', DealKind::Exchange->value)
            ->whereIn('status', DealStatus::values([DealStatus::Scheduled, DealStatus::Shipped]))
            ->where(fn ($q) => $q
                ->where(fn ($a) => $a->whereNull('seller_received_at')->where('buyer_received_at', '<', $cutoff))
                ->orWhere(fn ($b) => $b->whereNull('buyer_received_at')->where('seller_received_at', '<', $cutoff)))
            ->chunkById(100, function (Collection $deals) use (&$count): void {
                foreach ($deals as $deal) {
                    DB::transaction(function () use ($deal): void {
                        $fresh = Deal::query()->lockForUpdate()->findOrFail($deal->id);
                        $fresh->forceFill([
                            'buyer_received_at' => $fresh->buyer_received_at ?? now(),
                            'seller_received_at' => $fresh->seller_received_at ?? now(),
                        ])->save();
                        $this->record($fresh, null, 'auto_confirmed');
                        $this->complete($fresh, null);
                    });
                    $count++;
                    $this->announce($deal->refresh(), null, 'completed');
                }
            });

        return $count + $this->autoConfirmPaidSales();
    }

    /**
     * Paid sales the buyer never confirmed: shipped ones after the auto-confirm period,
     * meet-ups some days after payment. Disputes stop this.
     */
    private function autoConfirmPaidSales(): int
    {
        $shippedCutoff = now()->subHours((int) config('fitwear.deals.auto_confirm_hours'));
        $meetupCutoff = now()->subDays((int) config('fitwear.payments.meetup_auto_confirm_days'));
        $count = 0;

        Deal::query()->where('kind', '!=', DealKind::Exchange->value)
            ->whereNull('buyer_received_at')
            ->whereIn('id', Payment::query()->where('status', 'paid')->select('deal_id'))
            ->where(fn ($q) => $q
                ->where(fn ($s) => $s->where('status', DealStatus::Shipped->value)->where('shipped_at', '<', $shippedCutoff))
                ->orWhere(fn ($m) => $m->where('status', DealStatus::Scheduled->value)
                    ->whereIn('id', Payment::query()->where('status', 'paid')->where('paid_at', '<', $meetupCutoff)->select('deal_id'))))
            ->chunkById(100, function (Collection $deals) use (&$count): void {
                foreach ($deals as $deal) {
                    $done = DB::transaction(function () use ($deal): bool {
                        $fresh = Deal::query()->lockForUpdate()->findOrFail($deal->id);
                        if (! in_array($fresh->status, [DealStatus::Scheduled, DealStatus::Shipped], true)) {
                            return false;
                        }
                        $fresh->forceFill(['buyer_received_at' => now()])->save();
                        $this->record($fresh, null, 'auto_confirmed');
                        $this->complete($fresh, null);

                        return true;
                    });
                    if ($done) {
                        $count++;
                        $this->announce($deal->refresh(), null, 'completed');
                    }
                }
            });

        return $count;
    }

    /**
     * The gateway confirmed payment: the handover can go ahead.
     */
    public function paymentReceived(Payment $payment): void
    {
        $deal = DB::transaction(function () use ($payment): ?Deal {
            $deal = Deal::query()->lockForUpdate()->find($payment->deal_id);
            if ($deal === null || $deal->status !== DealStatus::AwaitingPayment) {
                return null;
            }
            $deal->forceFill(['status' => DealStatus::Scheduled])->save();
            $this->record($deal, $payment->payer, 'paid', ['total_minor' => $payment->total_minor]);

            return $deal;
        });

        if ($deal !== null) {
            $this->announce($deal, $payment->payer, 'paid', notifyBoth: true);
        }
    }

    /**
     * A member says something is wrong with a paid deal. The money stays held until an admin decides.
     */
    public function openDispute(User $actor, Deal $deal, DisputeReason $reason, ?string $details): Deal
    {
        $deal = DB::transaction(function () use ($actor, $deal, $reason, $details): Deal {
            $deal = $this->locked($actor, $deal);
            $allowed = in_array($deal->status, [DealStatus::Scheduled, DealStatus::Shipped], true)
                && $this->payments->heldPayment($deal) !== null;
            if (! $allowed) {
                throw new ApiException(409, __('messages.disputes.not_allowed'), 'invalid_transition');
            }

            Dispute::query()->create([
                'deal_id' => $deal->id,
                'opened_by' => $actor->id,
                'reason' => $reason,
                'details' => filled($details) ? trim((string) $details) : null,
                'status' => DisputeStatus::Open,
                'previous_deal_status' => $deal->status->value,
            ]);
            $deal->forceFill(['status' => DealStatus::Disputed])->save();
            $this->record($deal, $actor, 'disputed', ['reason' => $reason]);

            return $deal;
        });

        return $this->announce($deal, $actor, 'disputed');
    }

    /**
     * The buyer takes the complaint back and the deal goes on.
     */
    public function withdrawDispute(User $actor, Deal $deal): Deal
    {
        $deal = DB::transaction(function () use ($actor, $deal): Deal {
            $deal = $this->locked($actor, $deal);
            $dispute = $this->openDisputeOf($deal);
            if ($deal->status !== DealStatus::Disputed || $dispute === null || $dispute->opened_by !== $actor->id) {
                throw new ApiException(409, __('messages.deals.not_allowed_now'), 'invalid_transition');
            }
            $dispute->forceFill(['status' => DisputeStatus::Withdrawn, 'resolved_at' => now()])->save();
            $deal->forceFill(['status' => DealStatus::from($dispute->previous_deal_status)])->save();
            $this->record($deal, $actor, 'dispute_withdrawn');

            return $deal;
        });

        return $this->announce($deal, $actor, 'dispute_withdrawn');
    }

    /**
     * An admin's decision: refund the payer, release to the payee, or split ([refundMinor] back).
     */
    public function resolveDispute(User $admin, Deal $deal, DisputeStatus $outcome, ?int $refundMinor, ?string $note): Deal
    {
        $deal = DB::transaction(function () use ($admin, $deal, $outcome, $refundMinor, $note): Deal {
            $deal = Deal::query()->lockForUpdate()->findOrFail($deal->id);
            $dispute = $this->openDisputeOf($deal);
            $held = $this->payments->heldPayment($deal);
            if ($deal->status !== DealStatus::Disputed || $dispute === null || $held === null) {
                throw new ApiException(409, __('messages.deals.not_allowed_now'), 'invalid_transition');
            }

            switch ($outcome) {
                case DisputeStatus::ResolvedRefund:
                    $this->payments->refund($held, null, $note, $admin);
                    $this->releaseItems($deal);
                    $deal->forceFill(['status' => DealStatus::Cancelled, 'cancelled_at' => now(), 'cancel_reason' => $note])->save();
                    break;
                case DisputeStatus::ResolvedSplit:
                    if ($refundMinor === null || $refundMinor <= 0 || $refundMinor >= $held->escrowMinor() - $held->refunded_minor) {
                        throw ValidationException::withMessages(['refund_minor' => __('messages.disputes.split_amount')]);
                    }
                    $this->payments->refund($held, $refundMinor, $note, $admin);
                    $this->complete($deal, null);
                    break;
                case DisputeStatus::ResolvedRelease:
                    $this->complete($deal, null);
                    break;
                default:
                    throw new ApiException(422, __('messages.disputes.bad_outcome'), 'bad_outcome');
            }

            $dispute->forceFill([
                'status' => $outcome,
                'refund_minor' => $outcome === DisputeStatus::ResolvedSplit ? $refundMinor : null,
                'resolution_note' => $note,
                'resolved_by' => $admin->id,
                'resolved_at' => now(),
            ])->save();
            $this->record($deal, null, 'dispute_resolved', ['outcome' => $outcome]);

            return $deal;
        });

        return $this->announce($deal, null, 'dispute_resolved');
    }

    /**
     * The dispute still waiting for a decision, if any.
     */
    public function openDisputeOf(Deal $deal): ?Dispute
    {
        return Dispute::query()->where('deal_id', $deal->id)->where('status', DisputeStatus::Open->value)->latest('id')->first();
    }

    /**
     * What [user] can do with [deal] right now; the app shows exactly these buttons.
     *
     * @return list<string>
     */
    public function actionsFor(Deal $deal, User $user): array
    {
        if (! $deal->involves($user)) {
            return [];
        }

        $isBuyer = $deal->buyer_id === $user->id;
        $actions = [];

        if (in_array($deal->status, DealStatus::negotiating(), true)) {
            if ($deal->isTurnOf($user)) {
                array_push($actions, 'accept', 'decline');
                if ($deal->kind->canCounter()) {
                    $actions[] = 'counter';
                }
            }
            if ($isBuyer) {
                $actions[] = 'cancel';
            }
        }

        if ($deal->status === DealStatus::Disputed) {
            if ($this->openDisputeOf($deal)?->opened_by === $user->id) {
                $actions[] = 'withdraw_dispute';
            }
        } elseif (in_array($deal->status, DealStatus::inProgress(), true)) {
            $paid = $this->payments->heldPayment($deal) !== null;
            if ($deal->status === DealStatus::AwaitingPayment && $this->payments->payerOf($deal)?->id === $user->id) {
                $actions[] = 'pay';
            }
            $arrangeable = [DealStatus::Accepted, DealStatus::AwaitingPayment, DealStatus::Scheduled];
            if ($isBuyer && in_array($deal->status, $arrangeable, true)) {
                $actions[] = 'arrange';
            }
            if (! $isBuyer && $deal->status === DealStatus::Scheduled && $deal->delivery_method === DeliveryMethod::Shipping) {
                $actions[] = 'mark_shipped';
            }
            $mine = $isBuyer ? $deal->buyer_received_at : $deal->seller_received_at;
            $handingOver = in_array($deal->status, [DealStatus::Scheduled, DealStatus::Shipped], true);
            if ($handingOver && $mine === null && ($isBuyer || $deal->kind === DealKind::Exchange)) {
                $actions[] = 'confirm_received';
            }
            if ($handingOver && $paid) {
                $actions[] = 'dispute';
            }
            $actions[] = 'cancel';
        }

        $window = (int) config('fitwear.deals.review_window_days');
        if ($deal->status === DealStatus::Completed
            && $deal->completed_at?->gt(now()->subDays($window))
            && ! $deal->reviews->contains('reviewer_id', $user->id)) {
            $actions[] = 'review';
        }

        return $actions;
    }

    private function complete(Deal $deal, ?User $actor): void
    {
        $deal->forceFill(['status' => DealStatus::Completed, 'completed_at' => now(), 'turn_user_id' => null])->save();

        $held = $this->payments->heldPayment($deal);
        if ($held !== null) {
            $this->payments->release($held);
        }

        Item::query()->whereKey($deal->item_id)->update(['status' => $deal->kind->completedItemStatus()->value]);
        $offered = $deal->offeredItems()->pluck('items.id');
        if ($offered->isNotEmpty()) {
            Item::query()->whereIn('id', $offered)->update(['status' => ItemStatus::Exchanged->value]);
        }

        foreach ([$deal->buyer, $deal->seller] as $party) {
            $party->ensureProfile()->increment('completed_deals_count');
        }

        $this->record($deal, $actor, 'completed');
    }

    /**
     * Declines other open negotiations that involve any of these items.
     *
     * @param  Collection<int, int>  $itemIds
     * @return Collection<int, Deal>
     */
    private function closeCompeting(Deal $accepted, Collection $itemIds): Collection
    {
        $competing = Deal::query()
            ->whereKeyNot($accepted->id)
            ->whereIn('status', DealStatus::values(DealStatus::negotiating()))
            ->where(fn ($q) => $q->whereIn('item_id', $itemIds)
                ->orWhereIn('id', DB::table('deal_items')->whereIn('item_id', $itemIds)->select('deal_id')))
            ->lockForUpdate()
            ->get();

        foreach ($competing as $deal) {
            $deal->forceFill(['status' => DealStatus::Declined, 'turn_user_id' => null, 'expires_at' => null])->save();
            $this->record($deal, null, 'unavailable');
        }

        return $competing;
    }

    private function releaseItems(Deal $deal): void
    {
        $ids = [$deal->item_id, ...$deal->offeredItems()->pluck('items.id')];
        Item::query()->whereIn('id', $ids)->where('status', ItemStatus::Reserved->value)
            ->update(['status' => ItemStatus::Active->value]);
    }

    /**
     * Validates the terms for a kind and returns them normalised.
     *
     * @param  array<string, mixed>  $data
     * @return array{amount_minor: ?int, top_up_minor: ?int, top_up_payer: ?DealParty, offered: Collection<int, Item>}
     */
    private function terms(User $buyer, Item $item, DealKind $kind, array $data): array
    {
        $offered = collect();
        $amount = null;
        $topUp = null;
        $payer = null;

        if ($kind === DealKind::Purchase) {
            $amount = $item->price_minor;
        } elseif ($kind === DealKind::Offer) {
            $amount = (int) ($data['amount_minor'] ?? 0);
            if ($amount < 1 || $amount > (int) $item->price_minor) {
                throw ValidationException::withMessages(['amount_minor' => __('messages.deals.amount_range')]);
            }
        } elseif ($kind === DealKind::Exchange) {
            $ids = array_values(array_unique($data['offered_item_ids'] ?? []));
            $max = (int) config('fitwear.deals.max_exchange_items');
            if ($ids === [] || count($ids) > $max) {
                throw ValidationException::withMessages(['offered_item_ids' => __('messages.deals.offer_items_count', ['max' => $max])]);
            }
            $offered = Item::query()->whereIn('ulid', $ids)->where('user_id', $buyer->id)
                ->where('status', ItemStatus::Active->value)->whereKeyNot($item->id)->get();
            if ($offered->count() !== count($ids)) {
                throw ValidationException::withMessages(['offered_item_ids' => __('messages.deals.offer_items_invalid')]);
            }
            $topUp = isset($data['top_up_minor']) && (int) $data['top_up_minor'] > 0 ? (int) $data['top_up_minor'] : null;
            if ($topUp !== null) {
                $payer = DealParty::tryFrom((string) ($data['top_up_payer'] ?? ''));
                if ($payer === null) {
                    throw ValidationException::withMessages(['top_up_payer' => __('messages.deals.top_up_payer_required')]);
                }
            }
        }

        return ['amount_minor' => $amount, 'top_up_minor' => $topUp, 'top_up_payer' => $payer, 'offered' => $offered];
    }

    private function assertCanDeal(User $buyer, Item $item): void
    {
        if ($item->user_id === $buyer->id) {
            throw new ApiException(422, __('messages.deals.own_item'), 'own_item');
        }
        if ($buyer->phone_verified_at === null) {
            throw new ApiException(403, __('messages.deals.phone_required'), 'phone_unverified');
        }
        if ($item->user !== null && $buyer->isBlockedWith($item->user)) {
            throw new ApiException(403, __('messages.chat.blocked'), 'blocked');
        }
    }

    private function assertKindAllowed(Item $item, DealKind $kind): void
    {
        $type = $item->deal_type;
        $allowed = match ($kind) {
            DealKind::Purchase => ($type?->needsPrice() ?? false) && $item->price_minor !== null,
            DealKind::Offer => ($type?->needsPrice() ?? false) && $item->negotiable && $item->price_minor !== null,
            DealKind::Exchange => $type?->acceptsExchange() ?? false,
            DealKind::Request => $type === DealType::GiveAway,
        };

        if (! $allowed) {
            throw ValidationException::withMessages(['kind' => __('messages.deals.kind_not_allowed')]);
        }
    }

    private function checkPayment(?PaymentMethod $payment, DeliveryMethod $delivery, Item $item): PaymentMethod
    {
        if ($payment === null) {
            throw ValidationException::withMessages(['payment_method' => __('messages.deals.payment_required')]);
        }
        if ($payment === PaymentMethod::InApp && ! $this->settings->get('payments_enabled', false)) {
            throw ValidationException::withMessages(['payment_method' => __('messages.deals.in_app_unavailable')]);
        }
        if ($payment === PaymentMethod::Cash && ($delivery !== DeliveryMethod::Meetup || ! $item->allow_cash_meetup)) {
            throw ValidationException::withMessages(['payment_method' => __('messages.deals.cash_not_allowed')]);
        }

        return $payment;
    }

    /**
     * Locks the deal and checks [actor] belongs to it.
     */
    private function locked(User $actor, Deal $deal): Deal
    {
        $fresh = Deal::query()->lockForUpdate()->findOrFail($deal->id);
        if (! $fresh->involves($actor)) {
            throw new ApiException(404, __('messages.not_found'), 'not_found');
        }

        return $fresh;
    }

    /**
     * Locks the deal and checks it is negotiating and waiting for [actor].
     */
    private function lockedForTurn(User $actor, Deal $deal): Deal
    {
        $fresh = $this->locked($actor, $deal);
        if (! in_array($fresh->status, DealStatus::negotiating(), true) || ! $fresh->isTurnOf($actor)) {
            throw new ApiException(409, __('messages.deals.not_your_turn'), 'invalid_transition');
        }

        return $fresh;
    }

    /**
     * Seller's typical reply time, smoothed so one slow answer doesn't dominate.
     */
    private function trackResponseTime(User $actor, Deal $deal): void
    {
        if ($actor->id !== $deal->seller_id || $deal->updated_at === null) {
            return;
        }

        $minutes = (int) max(0, round($deal->updated_at->diffInMinutes(now())));
        $profile = $actor->ensureProfile();
        $previous = $profile->response_time_minutes;
        $profile->forceFill([
            'response_time_minutes' => $previous === null ? $minutes : (int) round($previous * 0.8 + $minutes * 0.2),
        ])->save();
    }

    /**
     * @param  array<string, mixed>  $data
     */
    private function record(Deal $deal, ?User $actor, string $type, array $data = []): void
    {
        $data = collect($data)->map(fn ($value) => match (true) {
            $value instanceof Collection => $value->pluck('ulid')->all(),
            $value instanceof BackedEnum => $value->value,
            default => $value,
        })->all();

        $deal->events()->create(['actor_id' => $actor?->id, 'type' => $type, 'data' => $data === [] ? null : $data]);
    }

    private function expiry(): CarbonInterface
    {
        return now()->addHours((int) config('fitwear.deals.offer_ttl_hours'));
    }

    /**
     * Chat card, realtime update and notification after a transition.
     * With no actor (expiry, auto-confirm, item gone) both members are told.
     */
    private function announce(Deal $deal, ?User $actor, string $type, bool $notifyBoth = false): Deal
    {
        $deal->load(['conversation', 'item', 'buyer', 'seller']);
        $this->chat->postDealCard($deal, $actor, $type);
        Realtime::send(new DealUpdated($deal));

        $recipients = $notifyBoth || $actor === null
            ? [$deal->buyer, $deal->seller]
            : [$actor->id === $deal->buyer_id ? $deal->seller : $deal->buyer];

        foreach ($recipients as $recipient) {
            $recipient->notify(new DealActivity($deal, $type, $actor?->name));
        }

        return $deal;
    }
}
