<?php

namespace App\Support\Push;

use Firebase\JWT\JWT;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use RuntimeException;

/**
 * Firebase Cloud Messaging HTTP v1 with a service account.
 * The OAuth access token is cached until shortly before it expires.
 */
class FcmPushSender implements PushSender
{
    private const TOKEN_URL = 'https://oauth2.googleapis.com/token';

    private const SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';

    private const TIMEOUT_SECONDS = 10;

    public function __construct(private string $projectId, private string $credentialsPath) {}

    /**
     * Sends through Firebase.
     */
    public function send(array $tokens, PushMessage $message): array
    {
        $invalid = [];
        $accessToken = $this->accessToken();
        $url = "https://fcm.googleapis.com/v1/projects/{$this->projectId}/messages:send";

        foreach ($tokens as $token) {
            try {
                $response = Http::withToken($accessToken)
                    ->timeout(self::TIMEOUT_SECONDS)
                    ->retry(2, 300, fn ($e): bool => $e instanceof ConnectionException, throw: false)
                    ->post($url, ['message' => [
                        'token' => $token,
                        'notification' => ['title' => $message->title, 'body' => $message->body],
                        'data' => $message->data,
                        'android' => ['priority' => 'high'],
                        'apns' => ['payload' => ['aps' => ['sound' => 'default']]],
                    ]]);
            } catch (ConnectionException $e) {
                report($e);

                continue;
            }

            $status = $response->json('error.status');
            if ($response->status() === 404 || $status === 'UNREGISTERED' || $status === 'INVALID_ARGUMENT') {
                $invalid[] = $token;
            } elseif ($response->failed()) {
                Log::warning('FCM send failed', ['status' => $response->status(), 'error' => $status]);
            }
        }

        return $invalid;
    }

    private function accessToken(): string
    {
        return Cache::remember('fcm.access_token', now()->addMinutes(50), function (): string {
            $credentials = json_decode((string) @file_get_contents($this->credentialsPath), true);
            if (! is_array($credentials) || ! isset($credentials['client_email'], $credentials['private_key'])) {
                throw new RuntimeException('FCM credentials file is missing or invalid.');
            }

            $now = time();
            $assertion = JWT::encode([
                'iss' => $credentials['client_email'],
                'scope' => self::SCOPE,
                'aud' => self::TOKEN_URL,
                'iat' => $now,
                'exp' => $now + 3600,
            ], $credentials['private_key'], 'RS256');

            $response = Http::asForm()->timeout(self::TIMEOUT_SECONDS)->post(self::TOKEN_URL, [
                'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                'assertion' => $assertion,
            ])->throw();

            return (string) $response->json('access_token');
        });
    }
}
