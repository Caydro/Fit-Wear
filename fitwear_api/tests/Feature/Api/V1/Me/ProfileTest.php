<?php

namespace Tests\Feature\Api\V1\Me;

use App\Models\City;
use App\Models\SizeValue;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class ProfileTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    public function test_profile_endpoints_require_sign_in(): void
    {
        $this->putJson('/api/v1/me', ['name' => 'X'])->assertUnauthorized();
        $this->getJson('/api/v1/me/sizes')->assertUnauthorized();
        $this->getJson('/api/v1/me/addresses')->assertUnauthorized();
    }

    public function test_updating_the_profile(): void
    {
        $this->actingAsMember();
        $cairo = City::query()->where('slug', 'cairo')->firstOrFail();

        $this->putJson('/api/v1/me', ['name' => 'Nour', 'bio' => 'Vintage lover', 'city_id' => $cairo->id, 'locale' => 'en'])
            ->assertOk()
            ->assertJsonPath('data.name', 'Nour')
            ->assertJsonPath('data.bio', 'Vintage lover')
            ->assertJsonPath('data.city.slug', 'cairo')
            ->assertJsonPath('data.locale', 'en')
            ->assertJsonPath('data.is_profile_complete', false);
    }

    public function test_profile_validation(): void
    {
        $this->actingAsMember();

        $this->putJson('/api/v1/me', ['name' => 'N', 'bio' => str_repeat('a', 301), 'city_id' => 999999, 'locale' => 'fr'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['name', 'bio', 'city_id', 'locale']);
    }

    public function test_avatar_is_re_encoded_and_can_be_removed(): void
    {
        Storage::fake('public');
        $user = $this->actingAsMember();

        $url = $this->postJson('/api/v1/me/avatar', ['avatar' => UploadedFile::fake()->image('me.png', 800, 600)])
            ->assertOk()
            ->json('data.avatar_url');

        $this->assertNotNull($url);
        $media = $user->refresh()->getFirstMedia('avatar');
        $this->assertSame('image/jpeg', $media->mime_type, 'the original is re-encoded, which drops EXIF/GPS data');
        $this->assertTrue($media->hasGeneratedConversion('thumb'));

        $this->deleteJson('/api/v1/me/avatar')->assertOk()->assertJsonPath('data.avatar_url', null);
    }

    public function test_avatar_rejects_non_images(): void
    {
        Storage::fake('public');
        $this->actingAsMember();

        $this->postJson('/api/v1/me/avatar', ['avatar' => UploadedFile::fake()->create('x.pdf', 10, 'application/pdf')])
            ->assertStatus(422)
            ->assertJsonValidationErrors('avatar');
    }

    public function test_my_sizes_are_replaced_as_a_whole(): void
    {
        $this->actingAsMember();
        $m = SizeValue::query()->where('value', 'M')->firstOrFail();
        $shoe = SizeValue::query()->where('value', '42')->whereHas('sizeSystem', fn ($q) => $q->where('code', 'shoe_eu'))->firstOrFail();

        $this->putJson('/api/v1/me/sizes', ['sizes' => [
            ['size_value_id' => $m->id, 'audience' => 'women'],
            ['size_value_id' => $shoe->id, 'audience' => 'women'],
        ]])->assertOk()->assertJsonCount(2, 'data')->assertJsonPath('data.1.size_system', 'shoe_eu');

        $this->putJson('/api/v1/me/sizes', ['sizes' => [['size_value_id' => $m->id, 'audience' => 'men']]])
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.audience', 'men');

        $this->putJson('/api/v1/me/sizes', ['sizes' => []])->assertOk()->assertJsonCount(0, 'data');
    }

    public function test_sizes_validation(): void
    {
        $this->actingAsMember();
        $m = SizeValue::query()->where('value', 'M')->firstOrFail();

        $this->putJson('/api/v1/me/sizes', ['sizes' => [
            ['size_value_id' => $m->id, 'audience' => 'women'],
            ['size_value_id' => $m->id, 'audience' => 'aliens'],
        ]])->assertStatus(422)->assertJsonValidationErrors(['sizes.0.size_value_id', 'sizes.1.audience']);
    }

    public function test_me_reports_linked_state(): void
    {
        $user = $this->actingAsMember(User::factory()->withVerifiedPhone()->create());

        $this->getJson('/api/v1/me')
            ->assertOk()
            ->assertJsonPath('data.id', $user->ulid)
            ->assertJsonPath('data.has_password', true)
            ->assertJsonPath('data.is_phone_verified', true)
            ->assertJsonPath('data.linked_providers', []);
    }
}
