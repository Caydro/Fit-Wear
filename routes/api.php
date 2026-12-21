<?php

use App\Http\Controllers\Api\V1\Auth\OtpController;
use App\Http\Controllers\Api\V1\Auth\RegisterController;
use App\Http\Controllers\Api\V1\Auth\SessionController;
use App\Http\Controllers\Api\V1\Auth\TokenRefreshController;
use App\Http\Controllers\Api\V1\ConfigController;
use App\Http\Controllers\Api\V1\Lookups\BrandController;
use App\Http\Controllers\Api\V1\Lookups\CategoryController;
use App\Http\Controllers\Api\V1\Lookups\CityController;
use App\Http\Controllers\Api\V1\Lookups\ColorController;
use App\Http\Controllers\Api\V1\Lookups\MaterialController;
use App\Http\Controllers\Api\V1\Lookups\SizeSystemController;
use App\Http\Controllers\Api\V1\Lookups\TagController;
use App\Http\Controllers\Api\V1\MeController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->name('v1.')->group(function (): void {
    // Public: startup config and lookups.
    Route::middleware('throttle:api')->group(function (): void {
        Route::get('config', ConfigController::class)->name('config');
        Route::get('categories', [CategoryController::class, 'index'])->name('categories.index');
        Route::get('size-systems', [SizeSystemController::class, 'index'])->name('size-systems.index');
        Route::get('materials', [MaterialController::class, 'index'])->name('materials.index');
        Route::get('colors', [ColorController::class, 'index'])->name('colors.index');
        Route::get('tags', [TagController::class, 'index'])->name('tags.index');
        Route::get('cities', [CityController::class, 'index'])->name('cities.index');
        Route::get('brands', [BrandController::class, 'index'])->name('brands.index');
    });

    // Authentication.
    Route::prefix('auth')->name('auth.')->group(function (): void {
        Route::post('otp/send', [OtpController::class, 'send'])->middleware('throttle:otp-send')->name('otp.send');
        Route::post('otp/verify', [OtpController::class, 'verify'])->middleware('throttle:otp-verify')->name('otp.verify');
        Route::post('register', RegisterController::class)->middleware(['throttle:register', 'idempotent'])->name('register');
        Route::post('login', [SessionController::class, 'store'])->middleware('throttle:login')->name('login');
        Route::post('refresh', TokenRefreshController::class)->middleware('throttle:refresh')->name('refresh');

        Route::middleware('auth:sanctum')->group(function (): void {
            Route::post('logout', [SessionController::class, 'destroy'])->name('logout');
            Route::post('logout-all', [SessionController::class, 'destroyAll'])->name('logout-all');
        });
    });

    // Signed-in user.
    Route::middleware(['auth:sanctum', 'active', 'throttle:api'])->group(function (): void {
        Route::get('me', [MeController::class, 'show'])->name('me.show');
    });
});
