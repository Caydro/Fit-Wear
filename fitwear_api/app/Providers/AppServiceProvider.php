<?php

namespace App\Providers;

use App\Support\Payments\FakeGateway;
use App\Support\Payments\PaymentGateway;
use App\Support\Payments\PaymobGateway;
use App\Support\Push\FcmPushSender;
use App\Support\Push\LogPushSender;
use App\Support\Push\PushSender;
use App\Support\Sms\LogSmsProvider;
use App\Support\Sms\SmsProvider;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Middleware\TrustProxies;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;
use Illuminate\Support\Str;
use RuntimeException;

/**
 * Chooses the SMS, payment and push services, and sets the rate limits.
 */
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

        $this->app->singleton(PaymentGateway::class, function (): PaymentGateway {
            $driver = config('fitwear.payments.gateway');
            $ttl = (int) config('fitwear.payments.checkout_ttl_seconds');

            if ($driver === 'fake' && $this->app->isProduction()) {
                throw new RuntimeException('The fake payment gateway must not be used in production.');
            }

            return match ($driver) {
                'fake' => new FakeGateway((string) config('app.key'), $ttl),
                'paymob' => new PaymobGateway(
                    rtrim((string) config('fitwear.payments.paymob.base_url'), '/'),
                    (string) config('fitwear.payments.paymob.secret_key'),
                    (string) config('fitwear.payments.paymob.public_key'),
                    (string) config('fitwear.payments.paymob.hmac_secret'),
                    array_values(array_map('intval', array_filter(explode(',', (string) config('fitwear.payments.paymob.integration_ids'))))),
                    (string) config('fitwear.payments.fallback_email'),
                    $ttl,
                ),
                default => throw new RuntimeException("Unknown payment gateway [{$driver}]."),
            };
        });

        $this->app->singleton(PushSender::class, function (): PushSender {
            $driver = config('fitwear.push.driver');

            return match ($driver) {
                'log' => new LogPushSender,
                'fcm' => new FcmPushSender(
                    (string) config('fitwear.push.fcm_project_id'),
                    (string) config('fitwear.push.fcm_credentials'),
                ),
                default => throw new RuntimeException("Unknown push driver [{$driver}]."),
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

        // Behind a load balancer the real client address comes in a header. Only believe it from
        // our own proxies, otherwise anyone could fake an address and escape the rate limits.
        $proxies = config('fitwear.trusted_proxies');
        if ($proxies !== []) {
            TrustProxies::at($proxies);
        }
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

        RateLimiter::for('login', fn (Request $request) => [
            Limit::perMinute(5)->by(Str::transliterate(Str::lower($request->string('email')).'|'.$request->ip())),
            // One address trying leaked passwords on many accounts.
            Limit::perMinute(30)->by('login-ip:'.$request->ip()),
        ]);

        RateLimiter::for('register', fn (Request $request) => Limit::perHour(10)->by($request->ip()));

        RateLimiter::for('refresh', fn (Request $request) => Limit::perMinute(30)->by($request->ip()));

        // "Max offers per hour" from the safety rules; actions on existing deals are looser.
        RateLimiter::for('deals', fn (Request $request) => Limit::perHour(20)->by($request->user()?->getAuthIdentifier() ?: $request->ip()));
        RateLimiter::for('deal-actions', fn (Request $request) => Limit::perMinute(30)->by($request->user()?->getAuthIdentifier() ?: $request->ip()));
        RateLimiter::for('messages', fn (Request $request) => Limit::perMinute(40)->by($request->user()?->getAuthIdentifier() ?: $request->ip()));
        RateLimiter::for('typing', fn (Request $request) => Limit::perMinute(20)->by($request->user()?->getAuthIdentifier() ?: $request->ip()));

        RateLimiter::for('reports', fn (Request $request) => Limit::perHour(20)->by($request->user()?->getAuthIdentifier() ?: $request->ip()));
        RateLimiter::for('payouts', fn (Request $request) => Limit::perHour(5)->by($request->user()?->getAuthIdentifier() ?: $request->ip()));
        RateLimiter::for('webhooks', fn (Request $request) => Limit::perMinute(300)->by($request->ip()));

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
