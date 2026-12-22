<?php

namespace App\Http\Resources;

use App\Models\Category;
use App\Models\Color;
use App\Models\Item;
use App\Models\Material;
use App\Models\SizeValue;
use App\Models\Tag;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Full listing. The exact location and completeness report are added only for the owner.
 *
 * @mixin Item
 */
class ItemResource extends JsonResource
{
    /** @var array<string, string>|null */
    private ?array $missingFields = null;

    /**
     * @param  array<string, string>  $missing
     */
    public function withMissingFields(array $missing): static
    {
        $this->missingFields = $missing;

        return $this;
    }

    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $isOwner = $this->isOwnedBy($request->user());
        $category = $this->category;

        return [
            'id' => $this->ulid,
            'status' => $this->status->value,
            'is_owner' => $isOwner,
            'title' => $this->title,
            'description' => $this->description,
            'category' => $category === null ? null : [
                'id' => $category->id,
                'name' => $category->localizedName(),
                'parent' => $category->parent ? ['id' => $category->parent->id, 'name' => $category->parent->localizedName()] : null,
                'size_systems' => $category->sizeSystems->pluck('code')->values(),
            ],
            'brand' => $this->brand ? BrandResource::make($this->brand)->resolve($request) : null,
            'brand_other' => $this->brand_other,
            'audience' => $this->audience?->value,
            'condition' => $this->condition?->value,
            'size' => $this->sizeValue === null ? null : $this->presentSize($this->sizeValue),
            'materials' => $this->materials->map(fn (Material $material): array => ['id' => $material->id, 'name' => $material->localizedName()])->values(),
            'material_other' => $this->material_other,
            'colors' => $this->colors->map(fn (Color $color): array => ['id' => $color->id, 'slug' => $color->slug, 'name' => $color->localizedName(), 'hex' => $color->hex])->values(),
            'tags' => $this->tags->map(fn (Tag $tag): array => ['id' => $tag->id, 'name' => $tag->localizedName()])->values(),
            'measurements' => $this->measurements ?? (object) [],
            'deal_type' => $this->deal_type?->value,
            'price' => $this->price_minor === null ? null : ['amount_minor' => $this->price_minor, 'currency' => $this->currency],
            'negotiable' => $this->negotiable,
            'allow_cash_meetup' => $this->allow_cash_meetup,
            'wanted' => [
                'text' => $this->wanted_text,
                'categories' => Category::query()->whereIn('id', $this->wanted_category_ids ?? [])->get()->map(fn (Category $c): array => ['id' => $c->id, 'name' => $c->localizedName()])->values(),
                'sizes' => SizeValue::query()->whereIn('id', $this->wanted_size_value_ids ?? [])->get()->map(fn (SizeValue $s): array => ['id' => $s->id, 'label' => $s->localizedLabel()])->values(),
            ],
            'location' => [
                'latitude' => $this->public_latitude,
                'longitude' => $this->public_longitude,
                'area' => $this->area,
                'city' => $this->city?->localizedName(),
                'exact_latitude' => $this->when($isOwner, $this->exact_latitude),
                'exact_longitude' => $this->when($isOwner, $this->exact_longitude),
            ],
            'delivery' => [
                'meetup' => $this->delivery_meetup,
                'shipping' => $this->delivery_shipping,
                'shipping_paid_by' => $this->shipping_paid_by?->value,
            ],
            'photos' => ItemPhotoResource::collection($this->getMedia('photos'))->resolve($request),
            'seller' => UserSummaryResource::make($this->user)->resolve($request),
            'is_favorite' => $request->user() !== null && $this->favoritedBy()->whereKey($request->user()->getAuthIdentifier())->exists(),
            'views_count' => $this->views_count,
            'favorites_count' => $this->favorites_count,
            'published_at' => $this->published_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),
            // Why a moderator is holding or hid the item; only its owner sees it.
            'moderation_note' => $this->when($isOwner, $this->moderation_note),
            'missing_fields' => $this->when($isOwner && $this->missingFields !== null, fn () => (object) $this->missingFields),
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private function presentSize(SizeValue $size): array
    {
        return [
            'id' => $size->id,
            'system' => $size->sizeSystem->code,
            'value' => $size->value,
            'label' => $size->localizedLabel(),
            'conversions' => $size->conversions,
        ];
    }
}
