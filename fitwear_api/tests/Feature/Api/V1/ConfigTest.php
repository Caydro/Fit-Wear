<?php

namespace Tests\Feature\Api\V1;

use App\Enums\FeeKey;
use App\Models\FeeSetting;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ConfigTest extends TestCase
{
    use RefreshDatabase;

    public function test_config_returns_startup_settings(): void
    {
        $this->getJson('/api/v1/config')
            ->assertOk()
            ->assertJsonPath('data.currency.code', 'EGP')
            ->assertJsonPath('data.currency.minor_unit', 2)
            ->assertJsonPath('data.app_version.minimum.android', '1.0.0')
            ->assertJsonPath('data.store_urls.android', 'https://play.google.com/store/apps/details?id=app.fitwear')
            ->assertJsonPath('data.fees.commission_rate_bps', 1000)
            ->assertJsonPath('data.limits.listing.max_photos', 10)
            ->assertJsonPath('data.feature_flags.item_video', false);
    }

    public function test_a_new_fee_version_replaces_the_previous_one_without_editing_it(): void
    {
        FeeSetting::query()->create(['key' => FeeKey::CommissionRateBps, 'value' => 800, 'effective_from' => now()->addSecond()]);

        $this->travel(2)->seconds();

        $this->getJson('/api/v1/config')->assertJsonPath('data.fees.commission_rate_bps', 800);
        $this->assertSame(2, FeeSetting::query()->where('key', FeeKey::CommissionRateBps)->count());
    }
}
