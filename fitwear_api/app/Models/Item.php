<?php

namespace App\Models;

use App\Enums\Audience;
use App\Enums\DealType;
use App\Enums\ItemCondition;
use App\Enums\ItemStatus;
use App\Enums\ShippingPayer;
use Database\Factories\ItemFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Str;
use Laravel\Scout\Searchable;
use Spatie\Image\Enums\Fit;
use Spatie\MediaLibrary\HasMedia;
use Spatie\MediaLibrary\InteractsWithMedia;
use Spatie\MediaLibrary\MediaCollections\Models\Media;

#[Fillable([
    'category_id', 'brand_id', 'brand_other', 'title', 'description', 'audience', 'condition',
    'size_value_id', 'material_other', 'measurements', 'deal_type', 'price_minor', 'currency',
    'negotiable', 'allow_cash_meetup', 'wanted_text', 'wanted_category_ids', 'wanted_size_value_ids',
    'area', 'delivery_meetup', 'delivery_shipping', 'shipping_paid_by',
])]
/**
 * A listing. Its exact place is stored but only ever sent to its owner.
 */
#[Hidden(['exact_latitude', 'exact_longitude'])]
class Item extends Model implements HasMedia
{
    /** @use HasFactory<ItemFactory> */
    use HasFactory, InteractsWithMedia, Searchable, SoftDeletes;

    public const MAX_PHOTOS = 10;

    /**
     * @var array<string, mixed>
     */
    protected $attributes = [
        'status' => 'draft',
        'currency' => 'EGP',
        'negotiable' => false,
        'allow_cash_meetup' => true,
        'delivery_meetup' => true,
        'delivery_shipping' => false,
    ];

    protected static function booted(): void
    {
        static::creating(function (Item $item): void {
            $item->ulid ??= (string) Str::ulid();
        });
    }

    public function getRouteKeyName(): string
    {
        return 'ulid';
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * @return BelongsTo<Category, $this>
     */
    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    /**
     * @return BelongsTo<Brand, $this>
     */
    public function brand(): BelongsTo
    {
        return $this->belongsTo(Brand::class);
    }

    /**
     * @return BelongsTo<SizeValue, $this>
     */
    public function sizeValue(): BelongsTo
    {
        return $this->belongsTo(SizeValue::class);
    }

    /**
     * @return BelongsTo<City, $this>
     */
    public function city(): BelongsTo
    {
        return $this->belongsTo(City::class);
    }

    /**
     * @return BelongsToMany<Material, $this>
     */
    public function materials(): BelongsToMany
    {
        return $this->belongsToMany(Material::class);
    }

    /**
     * @return BelongsToMany<Color, $this>
     */
    public function colors(): BelongsToMany
    {
        return $this->belongsToMany(Color::class);
    }

    /**
     * @return BelongsToMany<Tag, $this>
     */
    public function tags(): BelongsToMany
    {
        return $this->belongsToMany(Tag::class);
    }

    /**
     * @param  Builder<Item>  $query
     */
    public function scopePubliclyVisible(Builder $query): void
    {
        $query->whereIn('status', array_map(fn (ItemStatus $status): string => $status->value, ItemStatus::publiclyVisible()));
    }

    /**
     * Members who saved this item.
     *
     * @return BelongsToMany<User, $this>
     */
    public function favoritedBy(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'favorites')->withPivot('created_at');
    }

    /**
     * The name of the search index.
     */
    public function searchableAs(): string
    {
        return 'items';
    }

    /**
     * Only live listings are searchable.
     */
    public function shouldBeSearchable(): bool
    {
        return $this->status === ItemStatus::Active && ! $this->trashed();
    }

    /**
     * Meilisearch gets brand and category names in both languages. The database engine can
     * only search real columns, so it gets those.
     *
     * @return array<string, mixed>
     */
    public function toSearchableArray(): array
    {
        if (config('scout.driver') === 'database') {
            return [
                'title' => $this->title,
                'description' => $this->description,
                'brand_other' => $this->brand_other,
            ];
        }

        $this->loadMissing(['brand', 'category.parent']);

        return [
            'id' => $this->id,
            'title' => $this->title,
            'description' => $this->description,
            'brand' => $this->brand?->name ?? $this->brand_other,
            'category_en' => $this->category?->name_en,
            'category_ar' => $this->category?->name_ar,
            'parent_en' => $this->category?->parent?->name_en,
            'parent_ar' => $this->category?->parent?->name_ar,
            'status' => $this->status->value,
        ];
    }

    /**
     * Whether this member listed it.
     */
    public function isOwnedBy(?User $user): bool
    {
        return $user !== null && $this->user_id === $user->id;
    }

    /**
     * Where the photos are kept.
     */
    public function registerMediaCollections(): void
    {
        $this->addMediaCollection('photos')
            ->acceptsMimeTypes(['image/jpeg', 'image/png', 'image/webp']);
    }

    /**
     * Sizes the app asks for: thumb (grid cards), medium (details), large (full-screen zoom).
     * Generated synchronously for now so photos appear immediately; move to the queue with Horizon.
     */
    public function registerMediaConversions(?Media $media = null): void
    {
        $this->addMediaConversion('thumb')->fit(Fit::Max, 400, 500)->format('webp')->nonQueued();
        $this->addMediaConversion('medium')->fit(Fit::Max, 900, 1125)->format('webp')->nonQueued();
        $this->addMediaConversion('large')->fit(Fit::Max, 1600, 2000)->format('webp')->nonQueued();
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'status' => ItemStatus::class,
            'audience' => Audience::class,
            'condition' => ItemCondition::class,
            'deal_type' => DealType::class,
            'shipping_paid_by' => ShippingPayer::class,
            'measurements' => 'array',
            'wanted_category_ids' => 'array',
            'wanted_size_value_ids' => 'array',
            'price_minor' => 'integer',
            'negotiable' => 'boolean',
            'allow_cash_meetup' => 'boolean',
            'delivery_meetup' => 'boolean',
            'delivery_shipping' => 'boolean',
            'exact_latitude' => 'float',
            'exact_longitude' => 'float',
            'public_latitude' => 'float',
            'public_longitude' => 'float',
            'published_at' => 'datetime',
            'views_count' => 'integer',
            'favorites_count' => 'integer',
        ];
    }
}
