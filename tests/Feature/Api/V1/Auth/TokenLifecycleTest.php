<?php

namespace Tests\Feature\Api\V1\Auth;

use App\Models\User;
use App\Services\Auth\TokenService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class TokenLifecycleTest extends TestCase
{
    use RefreshDatabase;

    public function test_me_requires_a_token(): void
    {
        $this->getJson('/api/v1/me')
            ->assertUnauthorized()
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'unauthenticated');
    }

    public function test_me_returns_the_signed_in_account(): void
    {
        $user = User::factory()->create();
        $tokens = app(TokenService::class)->issue($user);

        $this->withToken($tokens->accessToken)
            ->getJson('/api/v1/me')
            ->assertOk()
            ->assertJsonPath('data.id', $user->ulid)
            ->assertJsonMissingPath('data.password');
    }

    public function test_an_expired_access_token_is_rejected(): void
    {
        $tokens = app(TokenService::class)->issue(User::factory()->create());

        $this->travel(config('fitwear.auth.access_token_ttl_minutes') + 1)->minutes();

        $this->withToken($tokens->accessToken)->getJson('/api/v1/me')->assertUnauthorized();
    }

    public function test_refreshing_rotates_both_tokens(): void
    {
        $user = User::factory()->create();
        $old = app(TokenService::class)->issue($user);

        $new = $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $old->refreshToken])
            ->assertOk()
            ->json('data.tokens');

        $this->assertNotSame($old->refreshToken, $new['refresh_token']);
        $this->assertSame(1, $user->tokens()->count(), 'the old access token is deleted');

        $this->app['auth']->forgetGuards();
        $this->withToken($new['access_token'])->getJson('/api/v1/me')->assertOk();
    }

    public function test_reusing_a_refresh_token_revokes_the_whole_family(): void
    {
        $user = User::factory()->create();
        $original = app(TokenService::class)->issue($user);

        $rotated = $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $original->refreshToken])->json('data.tokens');

        // An attacker replays the stolen, already-used token.
        $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $original->refreshToken])
            ->assertUnauthorized();

        // The legitimate holder of the newest token is signed out too.
        $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $rotated['refresh_token']])
            ->assertUnauthorized();
        $this->assertSame(0, $user->tokens()->count());
    }

    public function test_an_expired_or_unknown_refresh_token_is_rejected(): void
    {
        $tokens = app(TokenService::class)->issue(User::factory()->create());

        $this->postJson('/api/v1/auth/refresh', ['refresh_token' => 'not-a-real-token'])->assertUnauthorized();

        $this->travel(config('fitwear.auth.refresh_token_ttl_days') + 1)->days();

        $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $tokens->refreshToken])->assertUnauthorized();
    }

    public function test_logout_revokes_this_device_only(): void
    {
        $user = User::factory()->create();
        $phone = app(TokenService::class)->issue($user, 'phone');
        $tablet = app(TokenService::class)->issue($user, 'tablet');

        $this->withToken($phone->accessToken)->postJson('/api/v1/auth/logout')->assertOk();

        $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $phone->refreshToken])->assertUnauthorized();
        $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $tablet->refreshToken])->assertOk();
    }

    public function test_logout_all_revokes_every_device(): void
    {
        $user = User::factory()->create();
        $phone = app(TokenService::class)->issue($user, 'phone');
        $tablet = app(TokenService::class)->issue($user, 'tablet');

        $this->withToken($phone->accessToken)->postJson('/api/v1/auth/logout-all')->assertOk();

        $this->postJson('/api/v1/auth/refresh', ['refresh_token' => $tablet->refreshToken])->assertUnauthorized();
        $this->assertSame(0, $user->tokens()->count());
    }

    public function test_a_suspended_user_with_a_valid_token_is_blocked(): void
    {
        $user = User::factory()->create();
        $tokens = app(TokenService::class)->issue($user);
        $user->forceFill(['status' => 'suspended'])->save();

        $this->withToken($tokens->accessToken)
            ->getJson('/api/v1/me')
            ->assertForbidden()
            ->assertJsonPath('code', 'account_blocked');
    }
}
