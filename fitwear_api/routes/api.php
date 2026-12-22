<?php

use App\Http\Controllers\Api\V1\Auth\OtpController;
use App\Http\Controllers\Api\V1\Auth\PasswordResetController;
use App\Http\Controllers\Api\V1\Auth\RegisterController;
use App\Http\Controllers\Api\V1\Auth\SessionController;
use App\Http\Controllers\Api\V1\Auth\SocialAuthController;
use App\Http\Controllers\Api\V1\Auth\TokenRefreshController;
use App\Http\Controllers\Api\V1\Chat\ConversationController;
use App\Http\Controllers\Api\V1\Chat\MeetingPlaceController;
use App\Http\Controllers\Api\V1\ConfigController;
use App\Http\Controllers\Api\V1\Deals\DealController;
use App\Http\Controllers\Api\V1\Discovery\FavoriteController;
use App\Http\Controllers\Api\V1\Discovery\ItemSearchController;
use App\Http\Controllers\Api\V1\Discovery\SavedSearchController;
use App\Http\Controllers\Api\V1\FeePreviewController;
use App\Http\Controllers\Api\V1\Items\ItemController;
use App\Http\Controllers\Api\V1\Items\ItemPhotoController;
use App\Http\Controllers\Api\V1\Items\ItemPublicationController;
use App\Http\Controllers\Api\V1\Items\MyItemController;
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
use App\Http\Controllers\Api\V1\Me\DeviceController;
use App\Http\Controllers\Api\V1\Me\NotificationController;
use App\Http\Controllers\Api\V1\Me\PhoneController;
use App\Http\Controllers\Api\V1\Me\ProfileController;
use App\Http\Controllers\Api\V1\Me\SizeController;
use App\Http\Controllers\Api\V1\MeController;
use App\Http\Controllers\Api\V1\Money\PaymentController;
use App\Http\Controllers\Api\V1\Money\WalletController;
use App\Http\Controllers\Api\V1\Places\PlaceController;
use App\Http\Controllers\Api\V1\Safety\ReportController;
use App\Http\Controllers\Api\V1\UserController;
use App\Http\Controllers\Api\V1\Users\BlockController;
use App\Http\Controllers\Api\V1\Users\UserReviewController;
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
        Route::get('users/{user}', [UserController::class, 'show'])->name('users.show');
        Route::get('users/{user}/items', [UserController::class, 'items'])->name('users.items');
        Route::get('users/{user}/reviews', [UserReviewController::class, 'index'])->name('users.reviews');
    });

    // Discovery is public; a token adds "my sizes", favourites and hides the member's own items.
    Route::middleware(['auth.optional', 'throttle:search'])->group(function (): void {
        Route::get('items', [ItemSearchController::class, 'index'])->name('items.index');
        Route::get('items/count', [ItemSearchController::class, 'count'])->name('items.count');
        Route::get('items/map', [ItemSearchController::class, 'map'])->name('items.map');
        Route::get('items/{item}/similar', [ItemSearchController::class, 'similar'])->name('items.similar');
        Route::get('search/suggestions', [ItemSearchController::class, 'suggestions'])->name('search.suggestions');
    });

    // Item details are public; the owner (with a token) also sees drafts and the exact location.
    Route::get('items/{item}', [ItemController::class, 'show'])
        ->middleware(['auth.optional', 'throttle:api'])
        ->name('items.show');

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

        Route::get('me/items', [MyItemController::class, 'index'])->name('me.items.index');
        Route::post('items/{item}/favorite', [FavoriteController::class, 'store'])->name('items.favorite.store');
        Route::delete('items/{item}/favorite', [FavoriteController::class, 'destroy'])->name('items.favorite.destroy');
        Route::get('me/favorites', [FavoriteController::class, 'index'])->name('me.favorites.index');
        Route::apiResource('me/saved-searches', SavedSearchController::class)->except('show')->parameters(['saved-searches' => 'savedSearch'])->names('me.saved-searches');
        Route::get('fees/preview', FeePreviewController::class)->name('fees.preview');
        Route::post('items', [ItemController::class, 'store'])->middleware('idempotent')->name('items.store');
        Route::put('items/{item}', [ItemController::class, 'update'])->name('items.update');
        Route::delete('items/{item}', [ItemController::class, 'destroy'])->name('items.destroy');
        Route::post('items/{item}/publish', [ItemPublicationController::class, 'store'])->name('items.publish');
        Route::patch('items/{item}/status', [ItemPublicationController::class, 'update'])->name('items.status');
        Route::post('items/{item}/photos', [ItemPhotoController::class, 'store'])->middleware('throttle:uploads')->name('items.photos.store');
        Route::put('items/{item}/photos/order', [ItemPhotoController::class, 'order'])->name('items.photos.order');
        Route::delete('items/{item}/photos/{media}', [ItemPhotoController::class, 'destroy'])->name('items.photos.destroy');

        // Deals.
        Route::post('items/{item}/deals', [DealController::class, 'store'])->middleware(['throttle:deals', 'idempotent'])->name('items.deals.store');
        Route::get('deals', [DealController::class, 'index'])->name('deals.index');
        Route::get('deals/{deal}', [DealController::class, 'show'])->name('deals.show');
        Route::middleware('throttle:deal-actions')->prefix('deals/{deal}')->name('deals.')->group(function (): void {
            Route::post('counter', [DealController::class, 'counter'])->middleware('throttle:deals')->name('counter');
            Route::post('accept', [DealController::class, 'accept'])->name('accept');
            Route::post('decline', [DealController::class, 'decline'])->name('decline');
            Route::post('cancel', [DealController::class, 'cancel'])->name('cancel');
            Route::post('arrange', [DealController::class, 'arrange'])->name('arrange');
            Route::post('ship', [DealController::class, 'ship'])->name('ship');
            Route::post('received', [DealController::class, 'received'])->name('received');
            Route::post('review', [DealController::class, 'review'])->name('review');
            Route::post('pay', [PaymentController::class, 'pay'])->name('pay');
            Route::post('dispute', [PaymentController::class, 'dispute'])->name('dispute');
            Route::post('dispute/withdraw', [PaymentController::class, 'withdrawDispute'])->name('dispute.withdraw');
        });

        // Wallet, payouts and invoices.
        Route::get('me/wallet', [WalletController::class, 'show'])->name('me.wallet.show');
        Route::get('me/wallet/transactions', [WalletController::class, 'transactions'])->name('me.wallet.transactions');
        Route::get('me/payouts', [WalletController::class, 'payouts'])->name('me.payouts.index');
        Route::post('me/payouts', [WalletController::class, 'requestPayout'])->middleware(['throttle:payouts', 'idempotent'])->name('me.payouts.store');
        Route::get('me/invoices', [WalletController::class, 'invoices'])->name('me.invoices.index');
        Route::get('me/invoices/{invoice}/link', [WalletController::class, 'invoiceLink'])->name('me.invoices.link');

        // Chat.
        Route::post('items/{item}/conversation', [ConversationController::class, 'store'])->name('items.conversation');
        Route::get('conversations', [ConversationController::class, 'index'])->name('conversations.index');
        Route::get('conversations/unread', [ConversationController::class, 'unread'])->name('conversations.unread');
        Route::get('conversations/{conversation}', [ConversationController::class, 'show'])->name('conversations.show');
        Route::get('conversations/{conversation}/messages', [ConversationController::class, 'messages'])->name('conversations.messages');
        Route::post('conversations/{conversation}/messages', [ConversationController::class, 'send'])->middleware('throttle:messages')->name('conversations.send');
        Route::post('conversations/{conversation}/read', [ConversationController::class, 'read'])->name('conversations.read');
        Route::post('conversations/{conversation}/typing', [ConversationController::class, 'typing'])->middleware('throttle:typing')->name('conversations.typing');

        // Where to meet: suggested in the chat, pinned once the other member agrees.
        Route::prefix('conversations/{conversation}/meeting-places')->name('conversations.meeting-places.')->scopeBindings()->group(function (): void {
            Route::get('suggestions', [MeetingPlaceController::class, 'suggestions'])->middleware('throttle:places')->name('suggestions');
            // Each suggestion is a Google lookup, so it counts against the places limit too.
            Route::post('/', [MeetingPlaceController::class, 'store'])->middleware(['throttle:messages', 'throttle:places', 'idempotent'])->name('store');
            Route::post('{meetingPlace}/accept', [MeetingPlaceController::class, 'accept'])->middleware('throttle:messages')->name('accept');
            Route::delete('{meetingPlace}', [MeetingPlaceController::class, 'destroy'])->middleware('throttle:messages')->name('destroy');
        });

        // Safety.
        Route::post('reports', [ReportController::class, 'store'])->middleware('throttle:reports')->name('reports.store');
        Route::get('me/blocks', [BlockController::class, 'index'])->name('me.blocks.index');
        Route::post('users/{user}/block', [BlockController::class, 'store'])->name('users.block');
        Route::delete('users/{user}/block', [BlockController::class, 'destroy'])->name('users.unblock');

        // Notifications.
        Route::get('me/notifications', [NotificationController::class, 'index'])->name('me.notifications.index');
        Route::post('me/notifications/read', [NotificationController::class, 'read'])->name('me.notifications.read');
        Route::post('me/devices', [DeviceController::class, 'store'])->name('me.devices.store');
        Route::delete('me/devices', [DeviceController::class, 'destroy'])->name('me.devices.destroy');

        Route::middleware('throttle:places')->prefix('places')->name('places.')->group(function (): void {
            Route::get('autocomplete', [PlaceController::class, 'autocomplete'])->name('autocomplete');
            Route::get('reverse-geocode', [PlaceController::class, 'reverseGeocode'])->name('reverse-geocode');
            Route::get('{placeId}', [PlaceController::class, 'show'])->name('show');
        });
    });

    // Payment providers call this; it is verified by signature, not by token.
    Route::post('payments/webhooks/{gateway}', [PaymentController::class, 'webhook'])
        ->middleware('throttle:webhooks')
        ->name('payments.webhook');
    Route::get('payments/return', [PaymentController::class, 'return'])->name('payments.return');
    Route::get('payments/fake/{payment}', [PaymentController::class, 'fakeShow'])->middleware('signed')->name('payments.fake.show');
    Route::post('payments/fake/{payment}', [PaymentController::class, 'fakeComplete'])->middleware('signed')->name('payments.fake.complete');
    Route::get('invoices/{invoice}/download', [WalletController::class, 'download'])->middleware(['signed', 'throttle:api'])->name('invoices.download');

    // Signed, expiring link (no token) so the export can be opened in a browser.
    Route::get('me/export/{export}/download', [AccountController::class, 'download'])
        ->middleware(['signed', 'throttle:api'])
        ->name('me.export.download');
});
