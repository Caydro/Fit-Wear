<?php

namespace App\Http\Resources;

use App\Enums\PaymentStatus;
use App\Models\Deal;
use App\Models\Dispute;
use App\Models\Payment;
use App\Models\User;
use App\Services\Chat\ContactMasker;
use App\Services\Deals\DealService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * A deal as one of its two members sees it, with the buttons they may use.
 *
 * @mixin Deal
 */
class DealResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $viewer = $request->user();
        $isBuyer = $viewer?->id === $this->buyer_id;
        $money = fn (?int $minor): ?array => $minor === null ? null : ['amount_minor' => $minor, 'currency' => $this->currency];

        return [
            'id' => $this->ulid,
            'conversation_id' => $this->conversation->ulid,
            'kind' => $this->kind->value,
            'status' => $this->status->value,
            'my_role' => $isBuyer ? 'buyer' : 'seller',
            'is_my_turn' => $viewer !== null && $this->isTurnOf($viewer),
            'actions' => $viewer === null ? [] : app(DealService::class)->actionsFor($this->resource, $viewer),
            'item' => new ItemCardResource($this->item),
            // What the seller offers, so the buyer only sees possible handover choices.
            'item_delivery' => [
                'meetup' => (bool) $this->item->delivery_meetup,
                'shipping' => (bool) $this->item->delivery_shipping,
                'allow_cash_meetup' => (bool) $this->item->allow_cash_meetup,
                'shipping_paid_by' => $this->item->shipping_paid_by?->value,
            ],
            'offered_items' => ItemCardResource::collection($this->whenLoaded('offeredItems')),
            'amount' => $money($this->amount_minor),
            'top_up' => $this->top_up_minor === null ? null : [
                ...$money($this->top_up_minor),
                'payer' => $this->top_up_payer?->value,
            ],
            // Contact details stay hidden until both agree, as in the chat.
            'message' => $this->accepted_at === null && $this->message !== null
                ? app(ContactMasker::class)->mask($this->message)
                : $this->message,
            'payment' => $this->paymentSummary($viewer),
            'dispute' => $this->disputeSummary($viewer),
            'other_party' => new UserSummaryResource($isBuyer ? $this->seller : $this->buyer),
            'delivery_method' => $this->delivery_method?->value,
            'payment_method' => $this->payment_method?->value,
            'arrangement_note' => $this->arrangement_note,
            'expires_at' => $this->expires_at?->toIso8601String(),
            'accepted_at' => $this->accepted_at?->toIso8601String(),
            'shipped_at' => $this->shipped_at?->toIso8601String(),
            'buyer_received_at' => $this->buyer_received_at?->toIso8601String(),
            'seller_received_at' => $this->seller_received_at?->toIso8601String(),
            'completed_at' => $this->completed_at?->toIso8601String(),
            'cancelled_at' => $this->cancelled_at?->toIso8601String(),
            'cancel_reason' => $this->cancel_reason,
            'events' => $this->whenLoaded('events', fn () => $this->events->map(fn ($event): array => [
                'type' => $event->type,
                'by_me' => $viewer !== null && $event->actor_id === $viewer->id,
                'data' => $event->data,
                'at' => $event->created_at?->toIso8601String(),
            ])->values()),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }

    /**
     * The open or settled payment, with the checkout link only for the payer.
     *
     * @return array<string, mixed>|null
     */
    private function paymentSummary(?User $viewer): ?array
    {
        $payment = Payment::query()->where('deal_id', $this->id)->whereNot('status', PaymentStatus::Failed->value)->latest('id')->first();
        if ($payment === null) {
            return null;
        }
        $money = fn (int $minor): array => ['amount_minor' => $minor, 'currency' => $payment->currency];

        return [
            'id' => $payment->ulid,
            'status' => $payment->status->value,
            'payer_is_me' => $viewer?->id === $payment->payer_id,
            'item' => $money($payment->item_minor),
            'top_up' => $money($payment->top_up_minor),
            'protection_fee' => $money($payment->protection_fee_minor + $payment->protection_vat_minor),
            'total' => $money($payment->total_minor),
            'refunded' => $money($payment->refunded_minor),
            'paid_at' => $payment->paid_at?->toIso8601String(),
        ];
    }

    /**
     * @return array<string, mixed>|null
     */
    private function disputeSummary(?User $viewer): ?array
    {
        $dispute = Dispute::query()->where('deal_id', $this->id)->latest('id')->first();

        return $dispute === null ? null : [
            'id' => $dispute->ulid,
            'status' => $dispute->status->value,
            'reason' => $dispute->reason->value,
            'opened_by_me' => $viewer?->id === $dispute->opened_by,
            'resolution_note' => $dispute->resolution_note,
            'created_at' => $dispute->created_at?->toIso8601String(),
        ];
    }
}
