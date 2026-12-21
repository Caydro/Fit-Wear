<?php

namespace Tests\Feature\Http;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Route;
use RuntimeException;
use Tests\TestCase;

class ApiInfrastructureTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $counter = 0;

        Route::middleware(['api', 'idempotent:required'])->post('/api/test/idempotent', function () use (&$counter) {
            $counter++;

            return response()->json(['success' => true, 'data' => ['call' => $counter]], 201);
        });

        Route::middleware('api')->get('/api/test/explode', fn () => throw new RuntimeException('secret internals'));
    }

    public function test_unknown_routes_use_the_error_envelope(): void
    {
        $this->getJson('/api/v1/nothing-here')
            ->assertNotFound()
            ->assertExactJson(['success' => false, 'code' => 'not_found', 'message' => __('messages.not_found')]);
    }

    public function test_server_errors_hide_internal_details(): void
    {
        $this->withoutExceptionHandling([RuntimeException::class]);

        $this->getJson('/api/test/explode')
            ->assertStatus(500)
            ->assertJsonPath('code', 'server_error')
            ->assertDontSee('secret internals');
    }

    public function test_security_and_language_headers_are_set(): void
    {
        $this->withHeader('Accept-Language', 'fr, ar;q=0.8')
            ->getJson('/api/v1/me')
            ->assertUnauthorized()
            ->assertJsonPath('message', __('messages.unauthenticated', [], 'ar'))
            ->assertHeader('X-Content-Type-Options', 'nosniff')
            ->assertHeader('X-Frame-Options', 'DENY')
            ->assertHeader('Content-Language', 'ar');
    }

    public function test_an_idempotency_key_replays_the_first_response(): void
    {
        $headers = ['Idempotency-Key' => 'key-123'];

        $this->postJson('/api/test/idempotent', ['a' => 1], $headers)->assertCreated()->assertJsonPath('data.call', 1);
        $this->postJson('/api/test/idempotent', ['a' => 1], $headers)
            ->assertCreated()
            ->assertJsonPath('data.call', 1)
            ->assertHeader('Idempotent-Replayed', 'true');
    }

    public function test_reusing_a_key_for_a_different_body_is_rejected(): void
    {
        $headers = ['Idempotency-Key' => 'key-456'];

        $this->postJson('/api/test/idempotent', ['a' => 1], $headers)->assertCreated();
        $this->postJson('/api/test/idempotent', ['a' => 2], $headers)
            ->assertStatus(422)
            ->assertJsonPath('code', 'idempotency_key_reused');
    }

    public function test_a_required_key_must_be_present(): void
    {
        $this->postJson('/api/test/idempotent', ['a' => 1])
            ->assertStatus(400)
            ->assertJsonPath('code', 'idempotency_key_missing');
    }
}
