<?php

/*
|--------------------------------------------------------------------------
| FitWear application settings
|--------------------------------------------------------------------------
|
| Every tunable number lives here (or in the database for values admins
| edit at runtime). Code reads them with config('fitwear.*') so that
| `php artisan config:cache` keeps working in production.
|
*/

return [

    // Addresses of our own load balancer, comma separated. Empty when clients connect directly.
    'trusted_proxies' => array_values(array_filter(array_map('trim', explode(',', (string) env('TRUSTED_PROXIES', ''))))),

    'supported_locales' => ['ar', 'en'],

    'currency' => [
        'code' => env('FITWEAR_CURRENCY', 'EGP'),
        'minor_unit' => 2,
    ],

    'auth' => [
        // Access tokens are short lived; the app refreshes them with a rotating refresh token.
        'access_token_ttl_minutes' => (int) env('FITWEAR_ACCESS_TOKEN_TTL', 60),
        'refresh_token_ttl_days' => (int) env('FITWEAR_REFRESH_TOKEN_TTL_DAYS', 30),
    ],

    'otp' => [
        'length' => 6,
        'ttl_seconds' => (int) env('FITWEAR_OTP_TTL', 300),
        'max_attempts' => 5,
        'resend_cooldown_seconds' => (int) env('FITWEAR_OTP_COOLDOWN', 60),
        'max_sends_per_phone_per_window' => 3,
        'send_window_minutes' => 10,
    ],

    'sms' => [
        // "log" writes the message to the log (development). Real providers are added behind App\Support\Sms\SmsProvider.
        'driver' => env('FITWEAR_SMS_DRIVER', 'log'),
    ],

    'pagination' => [
        'default_per_page' => 20,
        'max_per_page' => 50,
    ],

    'lookups' => [
        'cache_ttl_seconds' => (int) env('FITWEAR_LOOKUPS_CACHE_TTL', 3600),
    ],

    'idempotency' => [
        'ttl_hours' => 24,
        'lock_seconds' => 10,
    ],

    'listing' => [
        'max_photos' => 10,
        'title_min' => 5,
        'title_max' => 80,
        'description_max' => 1000,
    ],

    'search' => [
        'distance_options_km' => [1, 5, 10, 25, 50],
    ],

    'deals' => [
        // Offers and counters without an answer expire after this.
        'offer_ttl_hours' => (int) env('FITWEAR_OFFER_TTL_HOURS', 48),
        // An exchange confirmed by one side completes after this with no dispute.
        'auto_confirm_hours' => (int) env('FITWEAR_AUTO_CONFIRM_HOURS', 72),
        'max_exchange_items' => 5,
        'review_window_days' => 30,
        'message_max' => 2000,
    ],

    'meetings' => [
        'suggested_places' => 6,
        'search_radius_meters' => 3000,
        // Further apart than this, the middle is likely nowhere useful: start at the item instead.
        'max_midpoint_km' => 60,
        // About 2 km: how coarsely a buyer's saved address counts towards the middle.
        'area_grid_degrees' => 0.02,
    ],

    'moderation' => [
        // Accounts younger than this get automatic checks on every new listing.
        'new_account_days' => (int) env('FITWEAR_MODERATION_NEW_ACCOUNT_DAYS', 7),
        // Distinct members reporting one item before it is hidden for review.
        'auto_hide_reports' => (int) env('FITWEAR_AUTO_HIDE_REPORTS', 3),
        // Words that hold a listing for review (both languages). Extend in production.
        'banned_words' => array_values(array_filter(array_map('trim', explode(',', (string) env(
            'FITWEAR_BANNED_WORDS',
            'replica,fake brand,first copy,كوبي,تقليد'
        ))))),
    ],

    'payments' => [
        // fake: local checkout page (development and tests). paymob: Paymob Egypt.
        'gateway' => env('PAYMENTS_GATEWAY', 'fake'),
        'checkout_ttl_seconds' => (int) env('PAYMENTS_CHECKOUT_TTL', 3600),
        // Paymob needs an email; members who signed up by phone use this address.
        'fallback_email' => env('PAYMENTS_FALLBACK_EMAIL', 'payments@fitwear.app'),
        // A paid meet-up sale the buyer never confirms completes after this many days.
        'meetup_auto_confirm_days' => (int) env('PAYMENTS_MEETUP_AUTO_CONFIRM_DAYS', 7),
        // A member's first payouts wait for an admin; later ones are approved at once.
        'manual_payouts' => (int) env('PAYOUTS_MANUAL_COUNT', 3),
        'paymob' => [
            'base_url' => env('PAYMOB_BASE_URL', 'https://accept.paymob.com'),
            'secret_key' => env('PAYMOB_SECRET_KEY'),
            'public_key' => env('PAYMOB_PUBLIC_KEY'),
            'hmac_secret' => env('PAYMOB_HMAC_SECRET'),
            // Comma-separated integration IDs (card, wallet...) offered at checkout.
            'integration_ids' => env('PAYMOB_INTEGRATION_IDS', ''),
        ],
    ],

    'push' => [
        // log: write to the log (development). fcm: Firebase Cloud Messaging HTTP v1.
        'driver' => env('FITWEAR_PUSH_DRIVER', 'log'),
        'fcm_project_id' => env('FCM_PROJECT_ID'),
        // Path to the Firebase service-account JSON. Keep it outside the web root.
        'fcm_credentials' => env('FCM_CREDENTIALS_PATH'),
    ],

];
