<?php

namespace App\Services\Admin;

use App\Models\Item;
use App\Models\User;
use Illuminate\Support\Str;
use Spatie\MediaLibrary\MediaCollections\Models\Media;

/**
 * Automatic checks on new listings from new accounts: banned words and photos already
 * used by someone else. A hit holds the listing for review instead of publishing it.
 */
class ModerationService
{
    /**
     * Why this listing should wait for a moderator, or null when it can go live.
     */
    public function holdReason(Item $item, User $owner): ?string
    {
        $newAccountDays = (int) config('fitwear.moderation.new_account_days');
        if ($owner->created_at !== null && $owner->created_at->lt(now()->subDays($newAccountDays))) {
            return null;
        }

        $text = Str::lower($item->title.' '.$item->description);
        foreach ((array) config('fitwear.moderation.banned_words') as $word) {
            if ($word !== '' && Str::contains($text, Str::lower($word))) {
                return 'banned_words';
            }
        }

        $hashes = $item->getMedia('photos')->map(fn (Media $media) => $media->getCustomProperty('sha256'))->filter()->values();
        if ($hashes->isNotEmpty()) {
            $reused = Media::query()
                ->where('model_type', $item->getMorphClass())
                ->where('model_id', '!=', $item->id)
                ->where('collection_name', 'photos')
                ->where(function ($query) use ($hashes): void {
                    foreach ($hashes as $hash) {
                        $query->orWhere('custom_properties->sha256', $hash);
                    }
                })
                ->whereIn('model_id', Item::query()->where('user_id', '!=', $owner->id)->select('id'))
                ->exists();
            if ($reused) {
                return 'duplicate_photos';
            }
        }

        return null;
    }
}
