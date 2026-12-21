<?php

namespace App\Http\Requests\Items;

use App\Enums\Audience;
use App\Enums\DealType;
use App\Enums\ItemCondition;
use App\Enums\ShippingPayer;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Field rules for creating or editing a listing. Every field is optional here so drafts can
 * be saved step by step; completeness is checked when publishing (ListingService).
 */
class SaveItemRequest extends FormRequest
{
    public const MEASUREMENT_KEYS = ['chest', 'waist', 'length', 'sleeve', 'inseam', 'foot_length'];

    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        $listing = config('fitwear.listing');

        return [
            'category_id' => ['sometimes', 'nullable', 'integer', Rule::exists('categories', 'id')->whereNotNull('parent_id')->where('is_active', true)],
            'brand_id' => ['sometimes', 'nullable', 'integer', Rule::exists('brands', 'id')->where('is_approved', true)],
            'brand_other' => ['sometimes', 'nullable', 'string', 'max:80'],
            'title' => ['sometimes', 'nullable', 'string', 'min:'.$listing['title_min'], 'max:'.$listing['title_max']],
            'description' => ['sometimes', 'nullable', 'string', 'max:'.$listing['description_max']],
            'audience' => ['sometimes', 'nullable', Rule::enum(Audience::class)],
            'condition' => ['sometimes', 'nullable', Rule::enum(ItemCondition::class)],
            'size_value_id' => ['sometimes', 'nullable', 'integer', Rule::exists('size_values', 'id')],
            'material_ids' => ['sometimes', 'array', 'max:5'],
            'material_ids.*' => ['integer', 'distinct', Rule::exists('materials', 'id')->where('is_active', true)],
            'material_other' => ['sometimes', 'nullable', 'string', 'max:60'],
            'color_ids' => ['sometimes', 'array', 'max:3'],
            'color_ids.*' => ['integer', 'distinct', Rule::exists('colors', 'id')->where('is_active', true)],
            'tag_ids' => ['sometimes', 'array', 'max:6'],
            'tag_ids.*' => ['integer', 'distinct', Rule::exists('tags', 'id')->where('is_active', true)],
            'measurements' => ['sometimes', 'nullable', 'array:'.implode(',', self::MEASUREMENT_KEYS)],
            'measurements.*' => ['nullable', 'integer', 'between:10,3000'],
            'deal_type' => ['sometimes', 'nullable', Rule::enum(DealType::class)],
            'price_minor' => ['sometimes', 'nullable', 'integer', 'min:100', 'max:10000000'],
            'negotiable' => ['sometimes', 'boolean'],
            'allow_cash_meetup' => ['sometimes', 'boolean'],
            'wanted_text' => ['sometimes', 'nullable', 'string', 'max:300'],
            'wanted_category_ids' => ['sometimes', 'nullable', 'array', 'max:5'],
            'wanted_category_ids.*' => ['integer', 'distinct', Rule::exists('categories', 'id')],
            'wanted_size_value_ids' => ['sometimes', 'nullable', 'array', 'max:10'],
            'wanted_size_value_ids.*' => ['integer', 'distinct', Rule::exists('size_values', 'id')],
            'latitude' => ['sometimes', 'nullable', 'numeric', 'between:-90,90', 'required_with:longitude'],
            'longitude' => ['sometimes', 'nullable', 'numeric', 'between:-180,180', 'required_with:latitude'],
            'area' => ['sometimes', 'nullable', 'string', 'max:120'],
            'delivery_meetup' => ['sometimes', 'boolean'],
            'delivery_shipping' => ['sometimes', 'boolean'],
            'shipping_paid_by' => ['sometimes', 'nullable', Rule::enum(ShippingPayer::class)],
        ];
    }
}
