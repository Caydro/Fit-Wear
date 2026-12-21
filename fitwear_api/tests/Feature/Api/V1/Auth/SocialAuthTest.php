<?php

namespace Tests\Feature\Api\V1\Auth;

use App\Models\SocialAccount;
use App\Models\User;
use Firebase\JWT\JWT;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class SocialAuthTest extends TestCase
{
    use RefreshDatabase;

    private const KID = 'test-key';

    private const GOOGLE_CLIENT = 'android-client.apps.googleusercontent.com';

    private string $privateKey = '';

    protected function setUp(): void
    {
        parent::setUp();

        // On Windows PHP needs the path to its openssl.cnf to generate keys; Linux finds it itself.
        $windowsConfig = dirname(PHP_BINARY).'/extras/ssl/openssl.cnf';
        $options = ['private_key_bits' => 2048, 'private_key_type' => OPENSSL_KEYTYPE_RSA];
        if (is_file($windowsConfig)) {
            $options['config'] = $windowsConfig;
        }
        $key = openssl_pkey_new($options);
        openssl_pkey_export($key, $this->privateKey, null, $options);
        $details = openssl_pkey_get_details($key);
        $b64 = fn (string $bytes): string => rtrim(strtr(base64_encode($bytes), '+/', '-_'), '=');
        $jwks = ['keys' => [[
            'kty' => 'RSA', 'alg' => 'RS256', 'use' => 'sig', 'kid' => self::KID,
            'n' => $b64($details['rsa']['n']), 'e' => $b64($details['rsa']['e']),
        ]]];

        Http::fake([
            'www.googleapis.com/*' => Http::response($jwks),
            'appleid.apple.com/*' => Http::response($jwks),
        ]);
        config([
            'services.google.client_ids' => [self::GOOGLE_CLIENT],
            'services.apple.client_ids' => ['app.fitwear'],
        ]);
    }

    /**
     * @param  array<string, mixed>  $overrides
     */
    private function googleToken(array $overrides = []): string
    {
        return JWT::encode([
            'iss' => 'https://accounts.google.com',
            'aud' => self::GOOGLE_CLIENT,
            'sub' => 'google-123',
            'email' => 'Laila@Example.com',
            'email_verified' => true,
            'iat' => time(),
            'exp' => time() + 3600,
            ...$overrides,
        ], $this->privateKey, 'RS256', self::KID);
    }

    public function test_a_first_google_sign_in_creates_a_member_with_a_verified_email(): void
    {
        $this->postJson('/api/v1/auth/social', ['provider' => 'google', 'id_token' => $this->googleToken(), 'name' => 'Laila'])
            ->assertCreated()
            ->assertJsonPath('data.is_new_user', true)
            ->assertJsonPath('data.user.email', 'laila@example.com')
            ->assertJsonPath('data.user.is_email_verified', true)
            ->assertJsonPath('data.user.linked_providers', ['google']);
    }

    public function test_the_same_google_account_signs_in_to_the_same_member(): void
    {
        $first = $this->postJson('/api/v1/auth/social', ['provider' => 'google', 'id_token' => $this->googleToken()])->json('data.user.id');

        $this->postJson('/api/v1/auth/social', ['provider' => 'google', 'id_token' => $this->googleToken()])
            ->assertOk()
            ->assertJsonPath('data.user.id', $first)
            ->assertJsonPath('data.is_new_user', false);
        $this->assertSame(1, SocialAccount::query()->count());
    }

    public function test_it_links_to_an_existing_member_whose_email_is_verified(): void
    {
        $member = User::factory()->create(['email' => 'laila@example.com']);

        $this->postJson('/api/v1/auth/social', ['provider' => 'google', 'id_token' => $this->googleToken()])
            ->assertOk()
            ->assertJsonPath('data.user.id', $member->ulid);
    }

    public function test_it_refuses_to_link_an_unverified_email_account(): void
    {
        User::factory()->unverified()->create(['email' => 'laila@example.com']);

        $this->postJson('/api/v1/auth/social', ['provider' => 'google', 'id_token' => $this->googleToken()])
            ->assertStatus(409);
        $this->assertSame(0, SocialAccount::query()->count());
    }

    public function test_tokens_for_another_app_or_issuer_or_expired_are_rejected(): void
    {
        foreach ([['aud' => 'someone-else'], ['iss' => 'https://evil.example'], ['exp' => time() - 3600]] as $bad) {
            $this->postJson('/api/v1/auth/social', ['provider' => 'google', 'id_token' => $this->googleToken($bad)])
                ->assertUnauthorized();
        }
        $this->postJson('/api/v1/auth/social', ['provider' => 'google', 'id_token' => 'not.a.jwt'])->assertUnauthorized();
        $this->assertSame(0, User::query()->count());
    }

    public function test_apple_checks_the_nonce(): void
    {
        $token = JWT::encode([
            'iss' => 'https://appleid.apple.com',
            'aud' => 'app.fitwear',
            'sub' => 'apple-001',
            'email' => 'hidden@privaterelay.appleid.com',
            'email_verified' => 'true',
            'nonce' => hash('sha256', 'raw-nonce'),
            'iat' => time(),
            'exp' => time() + 600,
        ], $this->privateKey, 'RS256', self::KID);

        $this->postJson('/api/v1/auth/social', ['provider' => 'apple', 'id_token' => $token, 'nonce' => 'other'])->assertUnauthorized();
        $this->postJson('/api/v1/auth/social', ['provider' => 'apple', 'id_token' => $token, 'nonce' => 'raw-nonce', 'name' => 'Omar'])
            ->assertCreated()
            ->assertJsonPath('data.user.name', 'Omar');
    }

    public function test_a_provider_without_configured_client_ids_is_unavailable(): void
    {
        config(['services.google.client_ids' => []]);

        $this->postJson('/api/v1/auth/social', ['provider' => 'google', 'id_token' => $this->googleToken()])
            ->assertUnauthorized()
            ->assertJsonPath('message', __('messages.auth.social_unavailable'));
    }
}
