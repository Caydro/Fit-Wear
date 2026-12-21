<?php

namespace Tests\Feature\Api\V1\Auth;

use App\Models\User;
use App\Support\Sms\SmsProvider;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Fakes\FakeSmsProvider;
use Tests\TestCase;

class OtpAuthTest extends TestCase
{
    use RefreshDatabase;

    private const PHONE = '+201001234567';

    private FakeSmsProvider $sms;

    protected function setUp(): void
    {
        parent::setUp();

        $this->sms = new FakeSmsProvider;
        $this->app->instance(SmsProvider::class, $this->sms);
    }

    public function test_sending_a_code_texts_the_phone_and_reports_timers(): void
    {
        $this->postJson('/api/v1/auth/otp/send', ['phone' => self::PHONE])
            ->assertStatus(202)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.expires_in', 300)
            ->assertJsonPath('data.resend_in', 60);

        $this->assertNotNull($this->sms->lastCodeFor(self::PHONE));
        $this->assertDatabaseMissing('otp_challenges', ['code_hash' => $this->sms->lastCodeFor(self::PHONE)]);
    }

    public function test_sending_rejects_a_phone_that_is_not_e164(): void
    {
        $this->postJson('/api/v1/auth/otp/send', ['phone' => '01001234567'])
            ->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonValidationErrors('phone');
    }

    public function test_resending_inside_the_cooldown_is_rejected_with_retry_after(): void
    {
        $this->postJson('/api/v1/auth/otp/send', ['phone' => self::PHONE])->assertStatus(202);

        $this->postJson('/api/v1/auth/otp/send', ['phone' => self::PHONE])
            ->assertStatus(429)
            ->assertJsonPath('code', 'rate_limited')
            ->assertHeader('Retry-After');
    }

    public function test_a_new_phone_gets_an_account_and_tokens(): void
    {
        $this->postJson('/api/v1/auth/otp/send', ['phone' => self::PHONE]);

        $response = $this->postJson('/api/v1/auth/otp/verify', [
            'phone' => self::PHONE,
            'code' => $this->sms->lastCodeFor(self::PHONE),
            'device_name' => 'Pixel 8',
        ]);

        $response->assertCreated()
            ->assertJsonPath('data.is_new_user', true)
            ->assertJsonPath('data.user.phone', self::PHONE)
            ->assertJsonPath('data.user.is_phone_verified', true)
            ->assertJsonPath('data.tokens.token_type', 'Bearer')
            ->assertJsonStructure(['data' => ['tokens' => ['access_token', 'refresh_token', 'expires_in', 'expires_at', 'refresh_expires_at']]]);

        $this->assertDatabaseHas('users', ['phone_e164' => self::PHONE]);
    }

    public function test_an_existing_phone_signs_in_to_the_same_account(): void
    {
        $user = User::factory()->withVerifiedPhone(self::PHONE)->create();
        $this->postJson('/api/v1/auth/otp/send', ['phone' => self::PHONE]);

        $this->postJson('/api/v1/auth/otp/verify', ['phone' => self::PHONE, 'code' => $this->sms->lastCodeFor(self::PHONE)])
            ->assertOk()
            ->assertJsonPath('data.is_new_user', false)
            ->assertJsonPath('data.user.id', $user->ulid);
    }

    public function test_a_wrong_code_is_rejected_and_counted(): void
    {
        $this->postJson('/api/v1/auth/otp/send', ['phone' => self::PHONE]);
        $wrong = $this->sms->lastCodeFor(self::PHONE) === '000000' ? '111111' : '000000';

        $this->postJson('/api/v1/auth/otp/verify', ['phone' => self::PHONE, 'code' => $wrong])
            ->assertStatus(422)
            ->assertJsonValidationErrors('code');

        $this->assertDatabaseHas('otp_challenges', ['phone_e164' => self::PHONE, 'attempts' => 1]);
        $this->assertDatabaseCount('users', 0);
    }

    public function test_too_many_wrong_codes_burn_the_challenge(): void
    {
        $this->postJson('/api/v1/auth/otp/send', ['phone' => self::PHONE]);
        $code = $this->sms->lastCodeFor(self::PHONE);
        $wrong = $code === '000000' ? '111111' : '000000';

        foreach (range(1, config('fitwear.otp.max_attempts')) as $attempt) {
            $this->postJson('/api/v1/auth/otp/verify', ['phone' => self::PHONE, 'code' => $wrong])->assertStatus(422);
        }

        $this->postJson('/api/v1/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code])
            ->assertStatus(422)
            ->assertJsonValidationErrors('code');
    }

    public function test_an_expired_code_is_rejected(): void
    {
        $this->postJson('/api/v1/auth/otp/send', ['phone' => self::PHONE]);
        $code = $this->sms->lastCodeFor(self::PHONE);

        $this->travel(config('fitwear.otp.ttl_seconds') + 1)->seconds();

        $this->postJson('/api/v1/auth/otp/verify', ['phone' => self::PHONE, 'code' => $code])
            ->assertStatus(422)
            ->assertJsonValidationErrors('code');
    }

    public function test_a_suspended_account_cannot_sign_in(): void
    {
        User::factory()->withVerifiedPhone(self::PHONE)->suspended()->create();
        $this->postJson('/api/v1/auth/otp/send', ['phone' => self::PHONE]);

        $this->postJson('/api/v1/auth/otp/verify', ['phone' => self::PHONE, 'code' => $this->sms->lastCodeFor(self::PHONE)])
            ->assertForbidden()
            ->assertJsonPath('code', 'account_blocked');
    }
}
