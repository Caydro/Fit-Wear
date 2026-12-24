<?php

namespace App\Services\Legal;

use App\Enums\LegalDocumentSlug;
use App\Models\LegalDocument;
use App\Models\User;
use App\Models\UserConsent;
use Illuminate\Validation\ValidationException;

/**
 * Tracks which versions of the terms and privacy policy a member accepted. Versions are
 * shared across languages: version 3 in Arabic and in English is the same text.
 */
class ConsentService
{
    /**
     * @return array<string, int> slug => latest published version
     */
    public function currentVersions(): array
    {
        return LegalDocument::query()
            ->published()
            ->selectRaw('slug, MAX(version) as version')
            ->groupBy('slug')
            ->pluck('version', 'slug')
            ->map(fn ($version): int => (int) $version)
            ->all();
    }

    /**
     * Whether the member agreed to the latest required texts.
     */
    public function hasAcceptedRequired(User $user): bool
    {
        $current = $this->currentVersions();

        foreach (LegalDocumentSlug::required() as $slug) {
            $version = $current[$slug->value] ?? null;

            if ($version === null) {
                continue;
            }

            $accepted = $user->consents()
                ->where('document_slug', $slug->value)
                ->where('version', $version)
                ->exists();

            if (! $accepted) {
                return false;
            }
        }

        return true;
    }

    /**
     * @param  list<array{slug: string, version: int}>  $documents
     *
     * @throws ValidationException when a version is not the current published one
     */
    public function accept(User $user, array $documents, ?string $ip): void
    {
        $current = $this->currentVersions();

        foreach ($documents as $index => $document) {
            if (($current[$document['slug']] ?? null) !== (int) $document['version']) {
                throw ValidationException::withMessages([
                    "documents.$index.version" => __('messages.legal.outdated_version'),
                ]);
            }
        }

        foreach ($documents as $document) {
            UserConsent::query()->firstOrCreate(
                ['user_id' => $user->id, 'document_slug' => $document['slug'], 'version' => (int) $document['version']],
                ['accepted_at' => now(), 'ip' => $ip],
            );
        }
    }
}
