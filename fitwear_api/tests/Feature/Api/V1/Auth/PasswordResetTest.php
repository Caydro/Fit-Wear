<?php

namespace Tests\Feature\Api\V1\Auth;

use App\Models\User;
use App\Notifications\PasswordResetCode;
use App\Services\Auth\TokenService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Notification;
use Tests\TestCase;

class PasswordResetTest extends TestCase
{
    use RefreshDatabase;

    private function sentCode(User $user): string
    {
        $code = null;
        Notification::assertSentTo($user, PasswordResetCode::class, function (PasswordResetCode $notification) use ($user, &$code): bool {
            preg_match('/\b(\d{6})\b/', implode(' ', $notification->toMail($user)->introLines), $matches);
            $code = $matches[1] ?? null;

            return true;
        });

        return (string) $code;
    }

    public function test_forgot_answers_the_same_for_known_and_unknown_emails(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'sara@example.com']);

        $known = $this->postJson('/api/v1/auth/password/forgot', ['email' => 'sara@example.com'])->assertStatus(202)->json();
        $unknown = $this->postJson('/api/v1/auth/password/forgot', ['email' => 'nobody@example.com'])->assertStatus(202)->json();

        $this->assertSame($known, $unknown);
        Notification::assertSentTo($user, PasswordResetCode::class);
        Notification::assertCount(1);
    }

    public function test_a_valid_code_sets_the_password_and_signs_out_other_devices(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'sara@example.com']);
        $oldSession = app(TokenService::class)->issue($user);

        $this->postJson('/api/v1/auth/password/forgot', ['email' => 'sara@example.com']);

        $this->postJson('/api/v1/auth/password/reset', [
            'email' => 'sara@example.com',
            'code' => $this->sentCode($user),
            'password' => 'newpass123',
            'password_confirmation' => 'newpass123',
        ])->assertOk()->assertJsonStructure(['data' => ['tokens' => ['access_token']]]);

        $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $oldSession->refreshToken])->assertUnauthorized();
        $this->postJson('/api/v1/auth/login', ['email' => 'sara@example.com', 'password' => 'newpass123'])->assertOk();
    }

    public function test_wrong_codes_are_limited_and_codes_expire(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'sara@example.com']);
        $this->postJson('/api/v1/auth/password/forgot', ['email' => 'sara@example.com']);
        $code = $this->sentCode($user);
        $wrong = $code === '000000' ? '111111' : '000000';
        $payload = ['email' => 'sara@example.com', 'password' => 'newpass123', 'password_confirmation' => 'newpass123'];

        foreach (range(1, 5) as $attempt) {
            $this->postJson('/api/v1/auth/password/reset', [...$payload, 'code' => $wrong])->assertStatus(422);
        }
        $this->postJson('/api/v1/auth/password/reset', [...$payload, 'code' => $code])
            ->assertStatus(422)
            ->assertJsonValidationErrors('code');
    }

    public function test_an_expired_code_is_rejected(): void
    {
        Notification::fake();
        $user = User::factory()->create(['email' => 'sara@example.com']);
        $this->postJson('/api/v1/auth/password/forgot', ['email' => 'sara@example.com']);
        $code = $this->sentCode($user);

        $this->travel(16)->minutes();

        $this->postJson('/api/v1/auth/password/reset', [
            'email' => 'sara@example.com', 'code' => $code, 'password' => 'newpass123', 'password_confirmation' => 'newpass123',
        ])->assertStatus(422);
    }
}
