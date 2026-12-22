<?php

namespace Database\Factories;

use App\Enums\DealKind;
use App\Enums\DealStatus;
use App\Models\Conversation;
use App\Models\Deal;
use App\Models\Item;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * An accepted purchase between a seller and a phone-verified buyer.
 *
 * @extends Factory<Deal>
 */
class DealFactory extends Factory
{
    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'item_id' => Item::factory()->active(),
            'seller_id' => fn (array $attributes) => Item::query()->find($attributes['item_id'])->user_id,
            'buyer_id' => User::factory()->withVerifiedPhone(),
            'conversation_id' => fn (array $attributes) => Conversation::query()->create([
                'item_id' => $attributes['item_id'],
                'buyer_id' => $attributes['buyer_id'],
                'seller_id' => $attributes['seller_id'],
            ])->id,
            'kind' => DealKind::Purchase,
            'status' => DealStatus::Accepted,
            'amount_minor' => 50000,
            'currency' => 'EGP',
        ];
    }
}
