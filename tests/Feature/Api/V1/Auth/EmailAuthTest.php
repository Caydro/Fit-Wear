<?php

namespace Tests\Feature\Api\V1\Auth;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EmailAuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_registering_creates_the_account_and_signs_in(): void
    {
        $this->postJson('/api/v1/auth/register', [
            'name' => 'Mona Adel',
            'email' => ' Mona@Example.com ',
            'password' => 'secret123',
            'password_confirmation' => 'secret123',
        ])
            ->assertCreated()
            ->assertJsonPath('data.user.email', 'mona@example.com')
            ->assertJsonPath('data.is_new_user', true)
            ->assertJsonStructure(['data' => ['tokens' => ['access_token', 'refresh_token']]]);

        $this->assertDatabaseHas('users', ['email' => 'mona@example.com']);
    }

    public function test_registering_validates_input(): void
    {
        User::factory()->create(['email' => 'taken@example.com']);

        $this->postJson('/api/v1/auth/register', [
            'name' => 'M',
            'email' => 'taken@example.com',
            'password' => 'short',
            'password_confirmation' => 'different',
        ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['name', 'email', 'password']);
    }

    public function test_validation_messages_follow_accept_language(): void
    {
        $this->withHeader('Accept-Language', 'ar')
            ->postJson('/api/v1/auth/register', [])
            ->assertStatus(422)
            ->assertHeader('Content-Language', 'ar')
            ->assertJsonPath('message', __('messages.validation_failed', [], 'ar'))
            ->assertJsonPath('errors.email.0', 'حقل البريد الإلكتروني مطلوب.');
    }

    public function test_signing_in_with_the_right_password_returns_tokens(): void
    {
        $user = User::factory()->create(['email' => 'sara@example.com']);

        $this->postJson('/api/v1/auth/login', ['email' => 'SARA@example.com', 'password' => 'password'])
            ->assertOk()
            ->assertJsonPath('data.user.id', $user->ulid);
    }

    public function test_a_wrong_password_and_an_unknown_email_get_the_same_answer(): void
    {
        User::factory()->create(['email' => 'sara@example.com']);

        $wrongPassword = $this->postJson('/api/v1/auth/login', ['email' => 'sara@example.com', 'password' => 'nope'])
            ->assertStatus(422)->json('errors.email');
        $unknownEmail = $this->postJson('/api/v1/auth/login', ['email' => 'ghost@example.com', 'password' => 'nope'])
            ->assertStatus(422)->json('errors.email');

        $this->assertSame($wrongPassword, $unknownEmail);
    }

    public function test_sign_in_is_rate_limited(): void
    {
        foreach (range(1, 5) as $attempt) {
            $this->postJson('/api/v1/auth/login', ['email' => 'sara@example.com', 'password' => 'nope'])->assertStatus(422);
        }

        $this->postJson('/api/v1/auth/login', ['email' => 'sara@example.com', 'password' => 'nope'])
            ->assertStatus(429)
            ->assertHeader('Retry-After');
    }

    public function test_a_suspended_account_cannot_sign_in(): void
    {
        User::factory()->suspended()->create(['email' => 'blocked@example.com']);

        $this->postJson('/api/v1/auth/login', ['email' => 'blocked@example.com', 'password' => 'password'])
            ->assertForbidden()
            ->assertJsonPath('code', 'account_blocked');
    }
}
