<?php

namespace Tests\Feature\Api\V1\Me;

use App\Models\LegalDocument;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class LegalConsentTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    public function test_legal_documents_are_public_and_localized(): void
    {
        $this->withHeader('Accept-Language', 'ar')->getJson('/api/v1/legal/terms')
            ->assertOk()
            ->assertJsonPath('data.title', 'شروط الاستخدام')
            ->assertJsonPath('data.version', 1);

        $this->withHeader('Accept-Language', 'en')->getJson('/api/v1/legal/prohibited-items')->assertOk()->assertJsonPath('data.locale', 'en');
        $this->getJson('/api/v1/legal/cookies')->assertNotFound();
    }

    public function test_accepting_the_current_versions_completes_the_profile(): void
    {
        $this->actingAsMember();

        $this->getJson('/api/v1/me')->assertJsonPath('data.has_accepted_terms', false);

        $this->postJson('/api/v1/me/consents', ['documents' => [
            ['slug' => 'terms', 'version' => 1],
            ['slug' => 'privacy', 'version' => 1],
        ]])
            ->assertOk()
            ->assertJsonPath('data.has_accepted_terms', true)
            ->assertJsonPath('data.is_profile_complete', true);
    }

    public function test_a_new_version_requires_acceptance_again(): void
    {
        $this->actingAsMember();
        $this->postJson('/api/v1/me/consents', ['documents' => [['slug' => 'terms', 'version' => 1], ['slug' => 'privacy', 'version' => 1]]]);

        LegalDocument::query()->create(['slug' => 'terms', 'locale' => 'en', 'version' => 2, 'title' => 'Terms', 'body' => 'v2', 'published_at' => now()]);

        $this->getJson('/api/v1/me')->assertJsonPath('data.has_accepted_terms', false);
        $this->postJson('/api/v1/me/consents', ['documents' => [['slug' => 'terms', 'version' => 1]]])
            ->assertStatus(422)
            ->assertJsonValidationErrors('documents.0.version');
    }
}
