<?php

use App\Http\Controllers\Api\V1\Auth\OtpController;
use App\Http\Controllers\Api\V1\Auth\PasswordResetController;
use App\Http\Controllers\Api\V1\Auth\RegisterController;
use App\Http\Controllers\Api\V1\Auth\SessionController;
use App\Http\Controllers\Api\V1\Auth\SocialAuthController;
use App\Http\Controllers\Api\V1\Auth\TokenRefreshController;
use App\Http\Controllers\Api\V1\ConfigController;
use App\Http\Controllers\Api\V1\LegalDocumentController;
use App\Http\Controllers\Api\V1\Lookups\BrandController;
use App\Http\Controllers\Api\V1\Lookups\CategoryController;
use App\Http\Controllers\Api\V1\Lookups\CityController;
use App\Http\Controllers\Api\V1\Lookups\ColorController;
use App\Http\Controllers\Api\V1\Lookups\MaterialController;
use App\Http\Controllers\Api\V1\Lookups\SizeSystemController;
use App\Http\Controllers\Api\V1\Lookups\TagController;
use App\Http\Controllers\Api\V1\Me\AccountController;
use App\Http\Controllers\Api\V1\Me\AddressController;
use App\Http\Controllers\Api\V1\Me\AvatarController;
use App\Http\Controllers\Api\V1\Me\ConsentController;
use App\Http\Controllers\Api\V1\Me\PhoneController;
use App\Http\Controllers\Api\V1\Me\ProfileController;
use App\Http\Controllers\Api\V1\Me\SizeController;
use App\Http\Controllers\Api\V1\MeController;
use App\Http\Controllers\Api\V1\Places\PlaceController;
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
        Route::get('legal/{slug}', [LegalDocumentController::class, 'show'])->name('legal.show');
    });

    // Authentication.
    Route::prefix('auth')->name('auth.')->group(function (): void {
        Route::post('otp/send', [OtpController::class, 'send'])->middleware('throttle:otp-send')->name('otp.send');
        Route::post('otp/verify', [OtpController::class, 'verify'])->middleware('throttle:otp-verify')->name('otp.verify');
        Route::post('register', RegisterController::class)->middleware(['throttle:register', 'idempotent'])->name('register');
        Route::post('login', [SessionController::class, 'store'])->middleware('throttle:login')->name('login');
        Route::post('refresh', TokenRefreshController::class)->middleware('throttle:refresh')->name('refresh');
        Route::post('social', SocialAuthController::class)->middleware('throttle:login')->name('social');
        Route::post('password/forgot', [PasswordResetController::class, 'forgot'])->middleware('throttle:password-forgot')->name('password.forgot');
        Route::post('password/reset', [PasswordResetController::class, 'reset'])->middleware('throttle:password-reset')->name('password.reset');

        Route::middleware('auth:sanctum')->group(function (): void {
            Route::post('logout', [SessionController::class, 'destroy'])->name('logout');
            Route::post('logout-all', [SessionController::class, 'destroyAll'])->name('logout-all');
        });
    });

    // Signed-in user.
    Route::middleware(['auth:sanctum', 'active', 'throttle:api'])->group(function (): void {
        Route::get('me', [MeController::class, 'show'])->name('me.show');
        Route::put('me', [ProfileController::class, 'update'])->name('me.update');
        Route::delete('me', [AccountController::class, 'destroy'])->name('me.destroy');
        Route::post('me/avatar', [AvatarController::class, 'store'])->middleware('throttle:uploads')->name('me.avatar.store');
        Route::delete('me/avatar', [AvatarController::class, 'destroy'])->name('me.avatar.destroy');
        Route::get('me/sizes', [SizeController::class, 'index'])->name('me.sizes.index');
        Route::put('me/sizes', [SizeController::class, 'update'])->name('me.sizes.update');
        Route::apiResource('me/addresses', AddressController::class)->except('show')->parameters(['addresses' => 'address'])->names('me.addresses');
        Route::post('me/consents', [ConsentController::class, 'store'])->name('me.consents.store');
        Route::post('me/phone', [PhoneController::class, 'send'])->middleware('throttle:otp-send')->name('me.phone.send');
        Route::post('me/phone/verify', [PhoneController::class, 'verify'])->middleware('throttle:otp-verify')->name('me.phone.verify');
        Route::post('me/export', [AccountController::class, 'requestExport'])->name('me.export.store');
        Route::get('me/export', [AccountController::class, 'showExport'])->name('me.export.show');

        Route::middleware('throttle:places')->prefix('places')->name('places.')->group(function (): void {
            Route::get('autocomplete', [PlaceController::class, 'autocomplete'])->name('autocomplete');
            Route::get('reverse-geocode', [PlaceController::class, 'reverseGeocode'])->name('reverse-geocode');
            Route::get('{placeId}', [PlaceController::class, 'show'])->name('show');
        });
    });

    // Signed, expiring link (no token) so the export can be opened in a browser.
    Route::get('me/export/{export}/download', [AccountController::class, 'download'])
        ->middleware(['signed', 'throttle:api'])
        ->name('me.export.download');
});
