<?php

namespace Database\Factories;

use App\Models\Brand;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/**
 * @extends Factory<Brand>
 */
class BrandFactory extends Factory
{
    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        $name = fake()->unique()->company();

        return [
            'slug' => Str::slug($name),
            'name' => $name,
            'name_ar' => null,
            'is_local' => false,
            'is_approved' => true,
        ];
    }

    /**
     * An Egyptian brand.
     */
    public function local(): static
    {
        return $this->state(fn (): array => ['is_local' => true]);
    }
}
