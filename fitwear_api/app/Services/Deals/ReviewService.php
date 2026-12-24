<?php

namespace App\Services\Deals;

use App\Enums\DealStatus;
use App\Exceptions\ApiException;
use App\Models\Deal;
use App\Models\Review;
use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;

/**
 * One review per member per completed deal, within the review window.
 * The reviewee's average and count are recalculated from the reviews table.
 */
class ReviewService
{
    /**
     * Saves a review and updates the other member's rating.
     */
    public function create(User $reviewer, Deal $deal, int $rating, ?string $comment): Review
    {
        if (! $deal->involves($reviewer)) {
            throw new ApiException(404, __('messages.not_found'), 'not_found');
        }

        $window = (int) config('fitwear.deals.review_window_days');
        if ($deal->status !== DealStatus::Completed || $deal->completed_at?->lt(now()->subDays($window))) {
            throw new ApiException(409, __('messages.reviews.not_allowed'), 'review_not_allowed');
        }

        $revieweeId = $deal->otherPartyId($reviewer);

        try {
            return DB::transaction(function () use ($reviewer, $deal, $rating, $comment, $revieweeId): Review {
                $review = Review::query()->create([
                    'deal_id' => $deal->id,
                    'reviewer_id' => $reviewer->id,
                    'reviewee_id' => $revieweeId,
                    'rating' => $rating,
                    'comment' => filled($comment) ? trim((string) $comment) : null,
                ]);

                $stats = Review::query()->where('reviewee_id', $revieweeId)
                    ->selectRaw('COUNT(*) as total, AVG(rating) as average')
                    ->first();

                User::query()->findOrFail($revieweeId)->ensureProfile()->forceFill([
                    'rating_count' => (int) $stats->total,
                    'rating_avg' => round((float) $stats->average, 2),
                ])->save();

                return $review;
            });
        } catch (UniqueConstraintViolationException) {
            throw new ApiException(409, __('messages.reviews.already'), 'already_reviewed');
        }
    }
}
