<?php

namespace App\Services\Admin;

use App\Enums\DisputeStatus;
use App\Enums\FeeKey;
use App\Enums\ItemStatus;
use App\Enums\PayoutStatus;
use App\Enums\ReportStatus;
use App\Enums\UserRole;
use App\Enums\UserStatus;
use App\Exceptions\ApiException;
use App\Models\Deal;
use App\Models\FeeSetting;
use App\Models\Item;
use App\Models\Payout;
use App\Models\Report;
use App\Models\User;
use App\Services\Auth\TokenService;
use App\Services\Deals\DealService;
use App\Services\Money\PayoutService;
use App\Services\Settings\AppSettings;
use App\Services\Settings\FeeSettings;
use App\Support\Lookups\LookupCache;
use Illuminate\Support\Facades\DB;

/**
 * Every staff action goes through here so it is checked and written to the audit log.
 * Moderators handle members, items and reports; money, fees and settings need an admin.
 */
class AdminActions
{
    public function __construct(
        private AuditLog $audit,
        private TokenService $tokens,
        private PayoutService $payouts,
        private DealService $deals,
        private AppSettings $settings,
        private FeeSettings $fees,
        private LookupCache $lookups,
    ) {}

    /**
     * Suspends or restores a member. Suspending signs them out everywhere.
     */
    public function setUserStatus(User $staff, User $member, UserStatus $status, ?string $note = null): User
    {
        $this->assertStaff($staff);
        if ($member->role->isStaff() && ! $staff->isAdmin()) {
            throw new ApiException(403, __('messages.forbidden'), 'forbidden');
        }

        $before = $member->status->value;
        $member->forceFill(['status' => $status])->save();
        if (! $status->canAuthenticate()) {
            // Suspended and banned members are signed out everywhere at once.
            $this->tokens->revokeAll($member);
        }
        $this->audit->record($staff, 'user.status', $member, ['status' => $before], ['status' => $status->value, 'note' => $note]);

        return $member;
    }

    /**
     * Makes someone staff, or a normal member again.
     */
    public function setUserRole(User $admin, User $member, UserRole $role): User
    {
        $this->assertAdmin($admin);
        $before = $member->role->value;
        $member->forceFill(['role' => $role])->save();
        $this->audit->record($admin, 'user.role', $member, ['role' => $before], ['role' => $role->value]);

        return $member;
    }

    /**
     * Hides a live item, approves one held for review, or puts a hidden one back.
     */
    public function setItemStatus(User $staff, Item $item, ItemStatus $status, ?string $note = null): Item
    {
        $this->assertStaff($staff);
        $allowed = [ItemStatus::Hidden, ItemStatus::Active, ItemStatus::Paused];
        if (! in_array($status, $allowed, true)) {
            throw new ApiException(422, __('messages.forbidden'), 'invalid_status');
        }

        $before = ['status' => $item->status->value, 'moderation_note' => $item->moderation_note];
        $item->forceFill([
            'status' => $status,
            'moderation_note' => $status === ItemStatus::Active ? null : $note,
            'published_at' => $status === ItemStatus::Active ? ($item->published_at ?? now()) : $item->published_at,
        ])->save();
        $this->audit->record($staff, 'item.status', $item, $before, ['status' => $status->value, 'moderation_note' => $note]);

        return $item;
    }

    /**
     * Closes a report with a decision.
     */
    public function resolveReport(User $staff, Report $report, ReportStatus $outcome, ?string $resolution): Report
    {
        $this->assertStaff($staff);
        $report->forceFill([
            'status' => $outcome,
            'handled_by' => $staff->id,
            'handled_at' => now(),
            'resolution' => $resolution,
        ])->save();
        $this->audit->record($staff, 'report.resolve', $report, null, ['status' => $outcome->value, 'resolution' => $resolution]);

        return $report;
    }

    /**
     * Allows a withdrawal to be paid.
     */
    public function approvePayout(User $admin, Payout $payout): Payout
    {
        $this->assertAdmin($admin);
        $result = $this->payouts->approve($payout, $admin);
        $this->audit->record($admin, 'payout.approve', $payout, ['status' => PayoutStatus::Requested->value], ['status' => $result->status->value]);

        return $result;
    }

    /**
     * Records that the bank transfer was made.
     */
    public function markPayoutPaid(User $admin, Payout $payout, ?string $reference): Payout
    {
        $this->assertAdmin($admin);
        $before = $payout->status->value;
        $result = $this->payouts->markPaid($payout, $admin, $reference);
        $this->audit->record($admin, 'payout.paid', $payout, ['status' => $before], ['status' => $result->status->value, 'reference' => $reference]);

        return $result;
    }

    /**
     * Refuses a withdrawal and returns the money to the wallet.
     */
    public function reversePayout(User $admin, Payout $payout, PayoutStatus $outcome, ?string $note): Payout
    {
        $this->assertAdmin($admin);
        $before = $payout->status->value;
        $result = $this->payouts->reverse($payout, $admin, $outcome, $note);
        $this->audit->record($admin, 'payout.reverse', $payout, ['status' => $before], ['status' => $result->status->value, 'note' => $note]);

        return $result;
    }

    /**
     * Decides who gets the held money.
     */
    public function resolveDispute(User $admin, Deal $deal, DisputeStatus $outcome, ?int $refundMinor, ?string $note): Deal
    {
        $this->assertAdmin($admin);
        $before = $deal->status->value;
        $result = $this->deals->resolveDispute($admin, $deal, $outcome, $refundMinor, $note);
        $this->audit->record($admin, 'dispute.resolve', $deal, ['deal_status' => $before], [
            'outcome' => $outcome->value,
            'refund_minor' => $refundMinor,
            'note' => $note,
        ]);

        return $result;
    }

    /**
     * Starts a new fee version from now; past deals keep the fees they were made with.
     */
    public function setFee(User $admin, FeeKey $key, int $value): void
    {
        $this->assertAdmin($admin);
        $before = $this->fees->current()[$key->value];
        DB::transaction(fn () => FeeSetting::query()->create(['key' => $key->value, 'value' => $value, 'effective_from' => now()]));
        $this->lookups->flush();
        $this->audit->record($admin, 'fee.set', null, [$key->value => $before], [$key->value => $value]);
    }

    /**
     * Changes an app switch and records it.
     */
    public function setSetting(User $admin, string $key, mixed $value): void
    {
        $this->assertAdmin($admin);
        $before = $this->settings->get($key);
        $this->settings->set($key, $value);
        $this->lookups->flush();
        $this->audit->record($admin, 'setting.set', null, [$key => $before], [$key => $value]);
    }

    private function assertStaff(User $user): void
    {
        if (! $user->role->isStaff()) {
            throw new ApiException(403, __('messages.forbidden'), 'forbidden');
        }
    }

    private function assertAdmin(User $user): void
    {
        if (! $user->isAdmin()) {
            throw new ApiException(403, __('messages.forbidden'), 'forbidden');
        }
    }
}
