<?php

namespace App\Providers;

use App\Support\Sms\LogSmsProvider;
use App\Support\Sms\SmsProvider;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;
use Illuminate\Support\Str;
use RuntimeException;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        $this->app->singleton(SmsProvider::class, function (): SmsProvider {
            $driver = config('fitwear.sms.driver');

            if ($driver === 'log' && $this->app->isProduction()) {
                throw new RuntimeException('The log SMS driver must not be used in production.');
            }

            return match ($driver) {
                'log' => new LogSmsProvider,
                default => throw new RuntimeException("Unknown SMS driver [{$driver}]."),
            };
        });
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        Model::preventLazyLoading(! $this->app->isProduction());

        $this->configureRateLimiting();
    }

    /**
     * Every limiter returns 429 with Retry-After, which the app honours.
     */
    private function configureRateLimiting(): void
    {
        RateLimiter::for('api', fn (Request $request) => Limit::perMinute(60)
            ->by($request->user()?->getAuthIdentifier() ?: $request->ip()));

        RateLimiter::for('otp-send', fn (Request $request) => [
            Limit::perHour(10)->by('otp-send-ip:'.$request->ip()),
            Limit::perMinutes(10, 5)->by('otp-send-phone:'.$request->string('phone')),
        ]);

        RateLimiter::for('otp-verify', fn (Request $request) => [
            Limit::perMinutes(10, 10)->by('otp-verify-phone:'.$request->string('phone')),
            Limit::perMinute(20)->by('otp-verify-ip:'.$request->ip()),
        ]);

        RateLimiter::for('login', fn (Request $request) => Limit::perMinute(5)
            ->by(Str::transliterate(Str::lower($request->string('email')).'|'.$request->ip())));

        RateLimiter::for('register', fn (Request $request) => Limit::perHour(10)->by($request->ip()));

        RateLimiter::for('refresh', fn (Request $request) => Limit::perMinute(30)->by($request->ip()));

        RateLimiter::for('search', fn (Request $request) => Limit::perMinute(90)
            ->by($request->user()?->getAuthIdentifier() ?: $request->ip()));

        RateLimiter::for('password-forgot', fn (Request $request) => [
            Limit::perHour(5)->by('forgot-email:'.Str::lower($request->string('email'))),
            Limit::perHour(20)->by('forgot-ip:'.$request->ip()),
        ]);

        RateLimiter::for('password-reset', fn (Request $request) => Limit::perMinutes(10, 10)
            ->by('reset:'.Str::lower($request->string('email')).'|'.$request->ip()));

        // A full listing is up to 10 photos plus an avatar; allow a burst.
        RateLimiter::for('uploads', fn (Request $request) => Limit::perMinute(30)
            ->by($request->user()?->getAuthIdentifier() ?: $request->ip()));

        // Each call may cost money at Google, so keep it tight per member.
        RateLimiter::for('places', fn (Request $request) => Limit::perMinute(30)
            ->by($request->user()?->getAuthIdentifier() ?: $request->ip()));
    }
}
