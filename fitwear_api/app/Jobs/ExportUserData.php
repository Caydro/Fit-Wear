<?php

namespace App\Jobs;

use App\Enums\DataExportStatus;
use App\Models\DataExport;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\Storage;
use Throwable;

/**
 * Builds a JSON copy of a member's data on the private disk. Safe to retry: a finished
 * export is left alone.
 */
class ExportUserData implements ShouldQueue
{
    use Queueable;

    public const DOWNLOAD_DAYS = 7;

    public int $tries = 3;

    public int $timeout = 120;

    /** @var list<int> */
    public array $backoff = [10, 60];

    public function __construct(public DataExport $export) {}

    /**
     * Collects the member's data into one file.
     */
    public function handle(): void
    {
        if ($this->export->status === DataExportStatus::Ready) {
            return;
        }

        $user = $this->export->user()->with(['profile.city', 'sizes.sizeValue.sizeSystem', 'addresses.city', 'consents', 'socialAccounts'])->firstOrFail();

        $payload = [
            'generated_at' => now()->toIso8601String(),
            'account' => [
                'id' => $user->ulid,
                'name' => $user->name,
                'email' => $user->email,
                'phone' => $user->phone_e164,
                'locale' => $user->locale,
                'created_at' => $user->created_at?->toIso8601String(),
            ],
            'profile' => [
                'bio' => $user->profile?->bio,
                'city' => $user->profile?->city?->name_en,
            ],
            'sizes' => $user->sizes->map(fn ($size): array => [
                'system' => $size->sizeValue->sizeSystem->code,
                'value' => $size->sizeValue->value,
                'audience' => $size->audience->value,
            ])->all(),
            'addresses' => $user->addresses->map(fn ($address): array => [
                'label' => $address->label,
                'latitude' => $address->latitude,
                'longitude' => $address->longitude,
                'area' => $address->area,
                'city' => $address->city?->name_en,
            ])->all(),
            'consents' => $user->consents->map(fn ($consent): array => [
                'document' => $consent->document_slug,
                'version' => $consent->version,
                'accepted_at' => $consent->accepted_at->toIso8601String(),
            ])->all(),
            'linked_sign_in' => $user->socialAccounts->pluck('provider')->map->value->all(),
        ];

        $path = 'exports/'.$user->ulid.'-'.$this->export->id.'.json';
        Storage::disk('local')->put($path, json_encode($payload, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE));

        $this->export->update([
            'status' => DataExportStatus::Ready,
            'path' => $path,
            'expires_at' => now()->addDays(self::DOWNLOAD_DAYS),
        ]);
    }

    /**
     * Marks the export as failed so the member can ask again.
     */
    public function failed(?Throwable $exception): void
    {
        $this->export->update(['status' => DataExportStatus::Failed]);
    }
}
