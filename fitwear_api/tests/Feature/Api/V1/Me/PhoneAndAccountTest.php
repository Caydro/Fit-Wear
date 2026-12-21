<?php

namespace Tests\Feature\Api\V1\Me;

use App\Models\Address;
use App\Models\User;
use App\Services\Auth\TokenService;
use App\Support\Sms\SmsProvider;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Concerns\ActsAsMember;
use Tests\Fakes\FakeSmsProvider;
use Tests\TestCase;

class PhoneAndAccountTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    public function test_a_member_adds_and_verifies_a_phone_number(): void
    {
        $sms = new FakeSmsProvider;
        $this->app->instance(SmsProvider::class, $sms);
        $this->actingAsMember();

        $this->postJson('/api/v1/me/phone', ['phone' => '+201112223334'])->assertStatus(202);
        $this->postJson('/api/v1/me/phone/verify', ['phone' => '+201112223334', 'code' => $sms->lastCodeFor('+201112223334')])
            ->assertOk()
            ->assertJsonPath('data.phone', '+201112223334')
            ->assertJsonPath('data.is_phone_verified', true);
    }

    public function test_a_phone_used_by_another_member_is_refused(): void
    {
        User::factory()->withVerifiedPhone('+201112223334')->create();
        $this->actingAsMember();

        $this->postJson('/api/v1/me/phone', ['phone' => '+201112223334'])
            ->assertStatus(422)
            ->assertJsonValidationErrors('phone');
    }

    public function test_deleting_the_account_needs_confirmation_and_the_password(): void
    {
        $this->actingAsMember();

        $this->deleteJson('/api/v1/me', [])->assertStatus(422)->assertJsonValidationErrors(['confirm', 'password']);
        $this->deleteJson('/api/v1/me', ['confirm' => true, 'password' => 'wrong'])->assertStatus(422)->assertJsonValidationErrors('password');
    }

    public function test_deleting_the_account_erases_personal_data_and_signs_out(): void
    {
        $user = User::factory()->withVerifiedPhone('+201112223334')->create(['email' => 'gone@example.com']);
        $tokens = app(TokenService::class)->issue($user);
        $this->withToken($tokens->accessToken);
        Address::factory()->for($user)->create();

        $this->deleteJson('/api/v1/me', ['confirm' => true, 'password' => 'password'])->assertOk();

        $deleted = User::withTrashed()->findOrFail($user->id);
        $this->assertSoftDeleted($deleted);
        $this->assertNull($deleted->email);
        $this->assertNull($deleted->phone_e164);
        $this->assertSame(0, Address::query()->count());
        $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $tokens->refreshToken])->assertUnauthorized();

        // The phone number can be used for a new account.
        $this->assertFalse(User::query()->where('phone_e164', '+201112223334')->exists());
    }

    public function test_a_phone_only_member_deletes_without_a_password(): void
    {
        $user = User::factory()->withVerifiedPhone()->create(['password' => null]);
        $this->actingAsMember($user);

        $this->deleteJson('/api/v1/me', ['confirm' => true])->assertOk();
    }

    public function test_data_export_is_prepared_and_downloadable_by_signed_link(): void
    {
        $this->actingAsMember(User::factory()->create(['name' => 'Export Me']));

        $this->postJson('/api/v1/me/export')->assertStatus(202);
        $url = $this->getJson('/api/v1/me/export')
            ->assertOk()
            ->assertJsonPath('data.status', 'ready')
            ->json('data.download_url');

        $this->get($url)->assertOk()->assertDownload('fitwear-data.json');
        $this->get($url.'tampered')->assertForbidden();
    }

    public function test_a_second_export_request_reuses_the_recent_one(): void
    {
        $this->actingAsMember();

        $this->postJson('/api/v1/me/export');
        $this->postJson('/api/v1/me/export');

        $this->assertDatabaseCount('data_exports', 1);
    }
}
