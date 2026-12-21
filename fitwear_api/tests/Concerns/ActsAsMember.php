<?php

namespace Tests\Concerns;

use App\Models\User;
use App\Services\Auth\TokenService;

trait ActsAsMember
{
    /**
     * Signs in as [user] (or a new one) through a real access token, like the app does.
     */
    protected function actingAsMember(?User $user = null): User
    {
        $user ??= User::factory()->create();
        // Switching members inside one test: drop the guard's remembered user.
        $this->app['auth']->forgetGuards();
        $this->withToken(app(TokenService::class)->issue($user)->accessToken);

        return $user;
    }
}
