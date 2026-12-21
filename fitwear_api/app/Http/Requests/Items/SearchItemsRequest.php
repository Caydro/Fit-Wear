<?php

namespace App\Http\Requests\Items;

use App\Enums\Audience;
use App\Enums\DealType;
use App\Enums\ItemCondition;
use App\Services\Discovery\ItemSort;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Filters shared by the feed, the live count, the map and saved searches.
 */
class SearchItemsRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public static function filterRules(): array
    {
        return [
            'q' => ['nullable', 'string', 'max:100'],
            'category_id' => ['nullable', 'integer', Rule::exists('categories', 'id')],
            'audience' => ['nullable', 'array', 'max:6'],
            'audience.*' => [Rule::enum(Audience::class)],
            'size_value_ids' => ['nullable', 'array', 'max:30'],
            'size_value_ids.*' => ['integer'],
            'my_sizes' => ['nullable', 'boolean'],
            'material_ids' => ['nullable', 'array', 'max:16'],
            'material_ids.*' => ['integer'],
            'brand_ids' => ['nullable', 'array', 'max:20'],
            'brand_ids.*' => ['integer'],
            'local_brands_only' => ['nullable', 'boolean'],
            'condition' => ['nullable', 'array', 'max:5'],
            'condition.*' => [Rule::enum(ItemCondition::class)],
            'color_ids' => ['nullable', 'array', 'max:19'],
            'color_ids.*' => ['integer'],
            'deal_type' => ['nullable', 'array', 'max:4'],
            'deal_type.*' => [Rule::enum(DealType::class)],
            'price_min' => ['nullable', 'integer', 'min:0'],
            'price_max' => ['nullable', 'integer', 'min:0'],
            'lat' => ['nullable', 'numeric', 'between:-90,90', 'required_with:lng'],
            'lng' => ['nullable', 'numeric', 'between:-180,180', 'required_with:lat'],
            'radius_km' => ['nullable', 'numeric', 'min:1', 'max:200'],
            'city_id' => ['nullable', 'integer', Rule::exists('cities', 'id')],
            'delivery' => ['nullable', Rule::in(['meetup', 'shipping'])],
        ];
    }

    /**
     * The same rules for filters nested under [prefix] (saved searches store them as "filters").
     *
     * @return array<string, mixed>
     */
    public static function nestedFilterRules(string $prefix): array
    {
        $rules = [];
        foreach (self::filterRules() as $key => $fieldRules) {
            $rules["{$prefix}.{$key}"] = array_map(
                fn ($rule) => is_string($rule) ? preg_replace('/^(required_with):(\w+)$/', '$1:'.$prefix.'.$2', $rule) : $rule,
                $fieldRules,
            );
        }

        return $rules;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            ...self::filterRules(),
            'sort' => ['nullable', Rule::enum(ItemSort::class)],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:'.config('fitwear.pagination.max_per_page')],
            'cursor' => ['nullable', 'string', 'max:512'],
        ];
    }
}
