<?php

namespace Database\Factories;

use App\Models\Address;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Address>
 */
class AddressFactory extends Factory
{
    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'label' => fake()->randomElement(['Home', 'Work']),
            'latitude' => fake()->latitude(29.9, 30.1),
            'longitude' => fake()->longitude(31.1, 31.4),
            'area' => fake()->streetName(),
            'is_default' => false,
        ];
    }
}
