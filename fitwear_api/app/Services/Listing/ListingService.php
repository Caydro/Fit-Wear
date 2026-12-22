<?php

namespace App\Services\Listing;

use App\Enums\ItemStatus;
use App\Exceptions\ApiException;
use App\Models\Category;
use App\Models\Item;
use App\Models\User;
use App\Services\Admin\ModerationService;
use App\Services\Geo\NearestCityResolver;
use App\Services\Geo\PublicLocation;
use App\Services\Legal\ConsentService;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Spatie\Image\Image;
use Spatie\MediaLibrary\MediaCollections\Models\Media;

/**
 * Creating, editing and publishing listings. Drafts accept partial data; publishing (and any
 * edit of a live listing) requires a complete, consistent listing.
 */
class ListingService
{
    private const PHOTO_MAX_EDGE = 2000;

    private const NEW_ACCOUNT_DAYS = 7;

    private const DAILY_LIMIT_NEW = 5;

    private const DAILY_LIMIT = 30;

    public function __construct(
        private PublicLocation $publicLocation,
        private NearestCityResolver $cities,
        private ConsentService $consents,
        private ModerationService $moderation,
    ) {}

    /**
     * @param  array<string, mixed>  $data  Validated SaveItemRequest data.
     */
    public function save(Item $item, array $data): Item
    {
        return DB::transaction(function () use ($item, $data): Item {
            $item->fill(Arr::except($data, ['material_ids', 'color_ids', 'tag_ids', 'latitude', 'longitude']));

            if (array_key_exists('measurements', $data)) {
                $item->measurements = $data['measurements'] === null ? null : array_filter($data['measurements'], fn ($value): bool => $value !== null);
            }

            if (array_key_exists('latitude', $data)) {
                $this->applyLocation($item, $data['latitude'], $data['longitude'] ?? null);
            }

            if ($item->deal_type !== null && ! $item->deal_type->needsPrice()) {
                $item->price_minor = null;
                $item->negotiable = false;
            }

            if (! $item->delivery_shipping) {
                $item->shipping_paid_by = null;
            }

            $item->save();

            foreach (['material_ids' => 'materials', 'color_ids' => 'colors', 'tag_ids' => 'tags'] as $key => $relation) {
                if (array_key_exists($key, $data)) {
                    $item->{$relation}()->sync($data[$key]);
                }
            }

            // A live listing must stay complete; a broken edit is rolled back.
            if ($item->status !== ItemStatus::Draft) {
                $this->assertComplete($item->refresh());
            }

            return $item;
        });
    }

    public function publish(Item $item, User $owner): Item
    {
        if (! $owner->isPhoneVerified()) {
            throw new ApiException(403, __('messages.listing.phone_required'), 'phone_unverified');
        }

        if (! $this->consents->hasAcceptedRequired($owner)) {
            throw new ApiException(403, __('messages.listing.terms_required'), 'terms_required');
        }

        if ($item->status === ItemStatus::Draft) {
            $this->assertDailyLimit($owner);
        }

        $this->assertComplete($item);

        // New accounts' listings with red flags wait for a moderator instead of going live.
        $hold = $item->status === ItemStatus::Draft ? $this->moderation->holdReason($item, $owner) : null;

        $item->forceFill([
            'status' => $hold === null ? ItemStatus::Active : ItemStatus::PendingReview,
            'moderation_note' => $hold,
            'published_at' => $hold === null ? ($item->published_at ?? now()) : $item->published_at,
        ])->save();

        return $item;
    }

    /**
     * Re-encodes the photo, which drops EXIF data (GPS location included) and caps its size.
     */
    public function addPhoto(Item $item, UploadedFile $file): Media
    {
        if ($item->getMedia('photos')->count() >= Item::MAX_PHOTOS) {
            throw ValidationException::withMessages(['photo' => __('messages.listing.too_many_photos', ['max' => Item::MAX_PHOTOS])]);
        }

        $cleanPath = tempnam(sys_get_temp_dir(), 'item').'.jpg';

        try {
            Image::load($file->getRealPath())
                ->width(self::PHOTO_MAX_EDGE)
                ->height(self::PHOTO_MAX_EDGE)
                ->format('jpg')
                ->save($cleanPath);

            return $item->addMedia($cleanPath)
                ->usingFileName('photo.jpg')
                // Hash of the original upload: the same photo listed by someone else is a red flag.
                ->withCustomProperties(['sha256' => hash_file('sha256', $file->getRealPath())])
                ->toMediaCollection('photos');
        } finally {
            if (is_file($cleanPath)) {
                @unlink($cleanPath);
            }
        }
    }

    /**
     * @param  list<int>  $mediaIds  Every photo id of the item, cover first.
     */
    public function reorderPhotos(Item $item, array $mediaIds): void
    {
        $existing = $item->getMedia('photos')->pluck('id')->sort()->values()->all();
        $requested = collect($mediaIds)->sort()->values()->all();

        if ($existing !== $requested) {
            throw ValidationException::withMessages(['ids' => __('messages.listing.photo_order_invalid')]);
        }

        Media::setNewOrder($mediaIds);
    }

    public function deletePhoto(Item $item, Media $media): void
    {
        abort_unless($media->model_type === $item->getMorphClass() && (int) $media->model_id === $item->id, 404);

        if ($item->status !== ItemStatus::Draft && $item->getMedia('photos')->count() <= 1) {
            throw ValidationException::withMessages(['photo' => __('messages.listing.last_photo')]);
        }

        $media->delete();
    }

    /**
     * Field => message for everything a listing still needs before it can go live.
     *
     * @return array<string, string>
     */
    public function missingFields(Item $item): array
    {
        $item->loadMissing(['category.sizeSystems', 'sizeValue', 'media']);
        $missing = [];

        if ($item->getMedia('photos')->isEmpty()) {
            $missing['photos'] = __('messages.listing.photo_required');
        }

        $titleLength = mb_strlen((string) $item->title);
        if ($titleLength < config('fitwear.listing.title_min') || $titleLength > config('fitwear.listing.title_max')) {
            $missing['title'] = __('messages.listing.title_required');
        }

        /** @var Category|null $category */
        $category = $item->category;
        if ($category === null) {
            $missing['category_id'] = __('messages.listing.category_required');
        }

        if ($item->audience === null) {
            $missing['audience'] = __('messages.listing.audience_required');
        } elseif ($category !== null && ! in_array($item->audience->value, $category->audiences, true)) {
            $missing['audience'] = __('messages.listing.audience_mismatch');
        }

        if ($item->condition === null) {
            $missing['condition'] = __('messages.listing.condition_required');
        }

        if ($category !== null && $category->sizeSystems->isNotEmpty()) {
            $allowed = $category->sizeSystems->pluck('id')->all();
            if ($item->sizeValue === null) {
                $missing['size_value_id'] = __('messages.listing.size_required');
            } elseif (! in_array($item->sizeValue->size_system_id, $allowed, true)) {
                $missing['size_value_id'] = __('messages.listing.size_mismatch');
            }
        }

        if ($item->deal_type === null) {
            $missing['deal_type'] = __('messages.listing.deal_type_required');
        } elseif ($item->deal_type->needsPrice() && $item->price_minor === null) {
            $missing['price_minor'] = __('messages.listing.price_required');
        }

        if ($item->exact_latitude === null || $item->exact_longitude === null) {
            $missing['location'] = __('messages.listing.location_required');
        }

        if (! $item->delivery_meetup && ! $item->delivery_shipping) {
            $missing['delivery'] = __('messages.listing.delivery_required');
        } elseif ($item->delivery_shipping && $item->shipping_paid_by === null) {
            $missing['shipping_paid_by'] = __('messages.listing.shipping_payer_required');
        }

        return $missing;
    }

    private function assertComplete(Item $item): void
    {
        $missing = $this->missingFields($item);

        if ($missing !== []) {
            throw ValidationException::withMessages($missing);
        }
    }

    private function assertDailyLimit(User $owner): void
    {
        $limit = $owner->created_at->greaterThan(now()->subDays(self::NEW_ACCOUNT_DAYS)) ? self::DAILY_LIMIT_NEW : self::DAILY_LIMIT;
        $publishedToday = Item::withTrashed()
            ->where('user_id', $owner->id)
            ->where('published_at', '>=', now()->startOfDay())
            ->count();

        if ($publishedToday >= $limit) {
            throw new ThrottleRequestsException(
                __('messages.listing.daily_limit', ['max' => $limit]),
                null,
                ['Retry-After' => (int) now()->diffInSeconds(now()->endOfDay())],
            );
        }
    }

    private function applyLocation(Item $item, mixed $latitude, mixed $longitude): void
    {
        if ($latitude === null || $longitude === null) {
            $item->forceFill([
                'exact_latitude' => null,
                'exact_longitude' => null,
                'public_latitude' => null,
                'public_longitude' => null,
                'city_id' => null,
            ]);

            return;
        }

        $latitude = (float) $latitude;
        $longitude = (float) $longitude;

        if ($item->exact_latitude === $latitude && $item->exact_longitude === $longitude) {
            return;
        }

        [$publicLat, $publicLng] = $this->publicLocation->offset($latitude, $longitude);

        $item->forceFill([
            'exact_latitude' => $latitude,
            'exact_longitude' => $longitude,
            'public_latitude' => $publicLat,
            'public_longitude' => $publicLng,
            'city_id' => $this->cities->resolve($latitude, $longitude)?->id,
        ]);
    }
}
