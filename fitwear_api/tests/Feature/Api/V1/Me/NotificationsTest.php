<?php

namespace Tests\Feature\Api\V1\Me;

use App\Models\DeviceToken;
use App\Models\Item;
use App\Models\User;
use App\Support\Push\FcmPushSender;
use App\Support\Push\PushMessage;
use App\Support\Push\PushSender;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class NotificationsTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    public function test_deal_activity_lands_in_the_notification_centre(): void
    {
        $item = Item::factory()->active()->create();
        $buyer = User::factory()->withVerifiedPhone()->create();
        $this->actingAsMember($buyer);
        $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase']);

        $this->actingAsMember($item->user);
        $id = $this->getJson('/api/v1/me/notifications')
            ->assertOk()
            ->assertJsonPath('meta.unread', 1)
            ->assertJsonPath('data.0.data.type', 'deal_offer_received')
            ->json('data.0.id');

        $this->postJson('/api/v1/me/notifications/read', ['ids' => [$id]])->assertJsonPath('data.unread', 0);
    }

    public function test_device_tokens_are_stored_hashed_and_move_between_accounts(): void
    {
        $first = $this->actingAsMember();
        $this->postJson('/api/v1/me/devices', ['token' => 'fcm-token-abc', 'platform' => 'android'])->assertCreated();
        $second = $this->actingAsMember();
        $this->postJson('/api/v1/me/devices', ['token' => 'fcm-token-abc', 'platform' => 'android'])->assertCreated();

        $this->assertSame(1, DeviceToken::query()->count());
        $this->assertSame($second->id, DeviceToken::query()->value('user_id'));
        $this->assertSame([], $first->refresh()->routeNotificationForPush());

        $this->deleteJson('/api/v1/me/devices', ['token' => 'fcm-token-abc'])->assertOk();
        $this->assertSame(0, DeviceToken::query()->count());
    }

    public function test_tokens_the_provider_rejects_are_forgotten(): void
    {
        $this->app->instance(PushSender::class, new class implements PushSender
        {
            public function send(array $tokens, PushMessage $message): array
            {
                return $tokens;
            }
        });
        $item = Item::factory()->active()->create();
        DeviceToken::query()->create(['user_id' => $item->user_id, 'token' => 'dead', 'token_hash' => hash('sha256', 'dead'), 'platform' => 'ios']);

        $this->actingAsMember(User::factory()->withVerifiedPhone()->create());
        $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase'])->assertCreated();

        $this->assertSame(0, DeviceToken::query()->count());
    }

    public function test_fcm_sender_signs_in_with_the_service_account_and_reports_dead_tokens(): void
    {
        $windowsConfig = dirname(PHP_BINARY).'/extras/ssl/openssl.cnf';
        $options = ['private_key_bits' => 2048, 'private_key_type' => OPENSSL_KEYTYPE_RSA];
        if (is_file($windowsConfig)) {
            $options['config'] = $windowsConfig;
        }
        $key = openssl_pkey_new($options);
        openssl_pkey_export($key, $privateKey, null, $options);
        $path = tempnam(sys_get_temp_dir(), 'fcm');
        file_put_contents($path, json_encode(['client_email' => 'push@example.iam.gserviceaccount.com', 'private_key' => $privateKey]));

        Http::fake([
            'oauth2.googleapis.com/*' => Http::response(['access_token' => 'oauth-token', 'expires_in' => 3600]),
            'fcm.googleapis.com/*' => Http::sequence()
                ->push(['name' => 'projects/p/messages/1'])
                ->push(['error' => ['status' => 'UNREGISTERED']], 404),
        ]);

        $invalid = (new FcmPushSender('p', $path))->send(['good', 'gone'], new PushMessage('Hi', 'There', ['type' => 'test']));
        @unlink($path);

        $this->assertSame(['gone'], $invalid);
        Http::assertSent(fn ($request) => str_contains($request->url(), 'fcm.googleapis.com/v1/projects/p/messages:send')
            && $request->hasHeader('Authorization', 'Bearer oauth-token')
            && $request['message']['data']['type'] === 'test');
    }

    public function test_config_publishes_the_realtime_key_but_never_the_secret(): void
    {
        config(['broadcasting.connections.reverb.key' => 'public-key', 'broadcasting.connections.reverb.secret' => 'top-secret']);
        cache()->flush();

        $response = $this->getJson('/api/v1/config')->assertJsonPath('data.realtime.key', 'public-key');
        $this->assertStringNotContainsString('top-secret', $response->getContent());
    }
}
