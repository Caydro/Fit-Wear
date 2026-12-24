<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\Settings\AppSettings;
use App\Services\Settings\FeeSettings;
use App\Support\Http\ApiResponse;
use App\Support\Lookups\LookupCache;
use Illuminate\Http\JsonResponse;

/**
 * Everything the app needs at startup: currency, limits, fees (for previews only, the server
 * always recalculates), minimum app version and feature flags.
 */
class ConfigController extends Controller
{
    /**
     * What the app needs at startup: versions, limits, fees and switches.
     */
    public function __invoke(LookupCache $cache, AppSettings $settings, FeeSettings $fees): JsonResponse
    {
        $data = $cache->remember('config', fn (): array => [
            'currency' => config('fitwear.currency'),
            'supported_locales' => config('fitwear.supported_locales'),
            'app_version' => [
                'minimum' => $settings->get('app.minimum_version', ['android' => '1.0.0', 'ios' => '1.0.0']),
                'latest' => $settings->get('app.latest_version', ['android' => '1.0.0', 'ios' => '1.0.0']),
            ],
            'store_urls' => $settings->get('app.store_urls', ['android' => null, 'ios' => null]),
            'maintenance' => (bool) $settings->get('app.maintenance', false),
            'feature_flags' => $settings->get('feature_flags', []),
            'payments_enabled' => (bool) $settings->get('payments_enabled', false),
            // Public connection details for the realtime chat. The secret never leaves the server.
            'realtime' => [
                'key' => config('broadcasting.connections.reverb.key'),
                'host' => config('broadcasting.connections.reverb.options.host'),
                'port' => (int) config('broadcasting.connections.reverb.options.port'),
                'scheme' => config('broadcasting.connections.reverb.options.scheme'),
            ],
            'fees' => $fees->current(),
            'limits' => [
                'listing' => config('fitwear.listing'),
                'page_size' => config('fitwear.pagination.default_per_page'),
            ],
            'search' => [
                'distance_options_km' => config('fitwear.search.distance_options_km'),
            ],
        ]);

        return ApiResponse::success($data);
    }
}
