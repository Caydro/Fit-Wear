<?php

namespace App\Http\Controllers\Api\V1\Me;

use App\Enums\DataExportStatus;
use App\Http\Controllers\Controller;
use App\Jobs\ExportUserData;
use App\Models\DataExport;
use App\Services\Auth\AccountDeletionService;
use App\Support\Http\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\URL;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * A copy of the member's data, and deleting the account.
 */
class AccountController extends Controller
{
    private const EXPORT_COOLDOWN_HOURS = 24;

    private const DOWNLOAD_LINK_MINUTES = 30;

    /**
     * Deletes the account. Members with a password must type it; everyone must confirm.
     */
    public function destroy(Request $request, AccountDeletionService $deletion): JsonResponse
    {
        $user = $request->user();
        $request->validate([
            'confirm' => ['required', 'accepted'],
            'password' => [$user->password !== null ? 'required' : 'nullable', 'string', 'max:191'],
        ]);

        if ($user->password !== null && ! Hash::check((string) $request->input('password'), $user->password)) {
            throw ValidationException::withMessages(['password' => __('auth.password')]);
        }

        $deletion->delete($user);

        return ApiResponse::success(null, __('messages.account.deleted'));
    }

    /**
     * Prepares a copy of the member's data, at most once a day.
     */
    public function requestExport(Request $request): JsonResponse
    {
        $user = $request->user();
        $recent = DataExport::query()
            ->where('user_id', $user->id)
            ->where('created_at', '>=', now()->subHours(self::EXPORT_COOLDOWN_HOURS))
            ->where('status', '!=', DataExportStatus::Failed->value)
            ->latest('id')
            ->first();

        $export = $recent ?? tap(DataExport::query()->create(['user_id' => $user->id]), function (DataExport $export): void {
            ExportUserData::dispatch($export);
        });

        return ApiResponse::success($this->present($export->refresh()), __('messages.account.export_requested'), 202);
    }

    /**
     * Whether the copy is ready, with a short-lived link.
     */
    public function showExport(Request $request): JsonResponse
    {
        $export = DataExport::query()->where('user_id', $request->user()->id)->latest('id')->first();

        return ApiResponse::success($export ? $this->present($export) : null);
    }

    /**
     * Signed, expiring link: works without a token so the phone can hand it to a browser.
     */
    public function download(Request $request, DataExport $export): StreamedResponse
    {
        abort_unless($export->status === DataExportStatus::Ready && $export->expires_at?->isFuture(), 404);

        return Storage::disk('local')->download($export->path, 'fitwear-data.json', ['Content-Type' => 'application/json']);
    }

    /**
     * @return array<string, mixed>
     */
    private function present(DataExport $export): array
    {
        $ready = $export->status === DataExportStatus::Ready && $export->expires_at?->isFuture();

        return [
            'status' => $export->status->value,
            'requested_at' => $export->created_at?->toIso8601String(),
            'expires_at' => $export->expires_at?->toIso8601String(),
            'download_url' => $ready
                ? URL::temporarySignedRoute('v1.me.export.download', now()->addMinutes(self::DOWNLOAD_LINK_MINUTES), ['export' => $export->id])
                : null,
        ];
    }
}
