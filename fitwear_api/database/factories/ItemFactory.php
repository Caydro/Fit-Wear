<?php

namespace Database\Factories;

use App\Enums\DealType;
use App\Enums\ItemCondition;
use App\Enums\ItemStatus;
use App\Models\Category;
use App\Models\Item;
use App\Models\SizeValue;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Item>
 */
class ItemFactory extends Factory
{
    /**
     * A complete, publishable listing (minus photos) for seeded categories.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory()->withVerifiedPhone(),
            'category_id' => fn () => Category::query()->where('slug', 't-shirts')->value('id'),
            'title' => 'Vintage cotton T-shirt',
            'description' => fake()->sentence(),
            'audience' => 'women',
            'condition' => ItemCondition::LikeNew,
            'size_value_id' => fn () => SizeValue::query()->where('value', 'M')->value('id'),
            'deal_type' => DealType::Sell,
            'price_minor' => 25000,
            'currency' => 'EGP',
            'exact_latitude' => 30.0566,
            'exact_longitude' => 31.3301,
            'public_latitude' => 30.0590,
            'public_longitude' => 31.3330,
            'area' => 'Nasr City',
            'delivery_meetup' => true,
        ];
    }

    /**
     * A listing others can see.
     */
    public function active(): static
    {
        return $this->state(fn (): array => ['status' => ItemStatus::Active, 'published_at' => now()]);
    }

    /**
     * A listing that isn't published yet.
     */
    public function draft(): static
    {
        return $this->state(fn (): array => ['status' => ItemStatus::Draft]);
    }
}
