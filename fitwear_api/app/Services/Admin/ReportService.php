<?php

namespace App\Services\Admin;

use App\Enums\ItemStatus;
use App\Enums\ReportReason;
use App\Enums\ReportStatus;
use App\Enums\ReportTarget;
use App\Exceptions\ApiException;
use App\Models\Item;
use App\Models\Message;
use App\Models\Report;
use App\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Member reports. Several reports from different members hide an item until a moderator
 * looks at it, so harmful listings come down quickly even at night.
 */
class ReportService
{
    /**
     * Files a report and hides the item once enough members reported it.
     */
    public function create(User $reporter, ReportTarget $type, string $targetId, ReportReason $reason, ?string $details): Report
    {
        $target = match ($type) {
            ReportTarget::Item => Item::query()->where('ulid', $targetId)->first(),
            ReportTarget::User => User::query()->where('ulid', $targetId)->first(),
            ReportTarget::Message => Message::query()->where('ulid', $targetId)->with('conversation')->first(),
        };

        // A member can only report a message from a chat they are part of.
        if ($target === null || ($target instanceof Message && ! $target->conversation->involves($reporter))) {
            throw new ApiException(404, __('messages.not_found'), 'not_found');
        }

        $ownerId = match (true) {
            $target instanceof Item => $target->user_id,
            $target instanceof User => $target->id,
            $target instanceof Message => $target->sender_id,
        };
        if ($ownerId === $reporter->id) {
            throw new ApiException(422, __('messages.reports.self'), 'self_report');
        }

        return DB::transaction(function () use ($reporter, $type, $target, $reason, $details): Report {
            $existing = Report::query()->where('reporter_id', $reporter->id)
                ->where('target_type', $type->value)->where('target_id', $target->getKey())
                ->where('status', ReportStatus::Open->value)->first();
            if ($existing !== null) {
                return $existing;
            }

            $report = Report::query()->create([
                'reporter_id' => $reporter->id,
                'target_type' => $type,
                'target_id' => $target->getKey(),
                'reason' => $reason,
                'details' => filled($details) ? trim((string) $details) : null,
                'status' => ReportStatus::Open,
            ]);

            if ($target instanceof Item) {
                $this->hideIfReportedOften($target);
            }

            return $report;
        });
    }

    private function hideIfReportedOften(Item $item): void
    {
        $reporters = Report::query()->where('target_type', ReportTarget::Item->value)->where('target_id', $item->id)
            ->where('status', ReportStatus::Open->value)->distinct()->count('reporter_id');

        if ($reporters >= (int) config('fitwear.moderation.auto_hide_reports') && $item->status === ItemStatus::Active) {
            $item->forceFill(['status' => ItemStatus::Hidden, 'moderation_note' => 'reported'])->save();
        }
    }
}
