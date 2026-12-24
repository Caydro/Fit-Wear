<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Which websites may call the API from a browser
    |--------------------------------------------------------------------------
    |
    | None by default. The phone app is not a browser and does not need this,
    | and the admin panel is on the same address as the API. If FitWear gets a
    | website, list its address in CORS_ALLOWED_ORIGINS, comma separated.
    |
    */

    'paths' => ['api/*'],

    'allowed_methods' => ['*'],

    'allowed_origins' => array_values(array_filter(array_map('trim', explode(',', (string) env('CORS_ALLOWED_ORIGINS', ''))))),

    'allowed_origins_patterns' => [],

    'allowed_headers' => ['*'],

    'exposed_headers' => [],

    'max_age' => 0,

    'supports_credentials' => false,

];
