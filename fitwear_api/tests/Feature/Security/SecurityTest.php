<?php

namespace Tests\Feature\Security;

use App\Enums\DealStatus;
use App\Enums\UserRole;
use App\Models\Address;
use App\Models\DataExport;
use App\Models\Deal;
use App\Models\DeviceToken;
use App\Models\Item;
use App\Models\Message;
use App\Models\User;
use App\Services\Chat\ContactMasker;
use App\Services\Money\Ledger;
use Illuminate\Contracts\Hashing\Hasher;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

/**
 * Attacks tried against the whole API rather than one feature.
 */
class SecurityTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    /** Routes that work without signing in, on purpose. A new one must be added here knowingly. */
    private const PUBLIC_ROUTES = [
        'v1.config', 'v1.categories.index', 'v1.size-systems.index', 'v1.materials.index', 'v1.colors.index',
        'v1.tags.index', 'v1.cities.index', 'v1.brands.index', 'v1.legal.show', 'v1.users.show', 'v1.users.items',
        'v1.users.reviews', 'v1.items.index', 'v1.items.count', 'v1.items.map', 'v1.items.similar',
        'v1.search.suggestions', 'v1.items.show', 'v1.auth.otp.send', 'v1.auth.otp.verify', 'v1.auth.register',
        'v1.auth.login', 'v1.auth.refresh', 'v1.auth.social', 'v1.auth.password.forgot', 'v1.auth.password.reset',
        // Protected by a signature instead of a token.
        'v1.payments.webhook', 'v1.payments.return', 'v1.payments.fake.show', 'v1.payments.fake.complete',
        'v1.invoices.download', 'v1.me.export.download',
    ];

    public function test_every_other_route_refuses_guests(): void
    {
        $checked = 0;
        foreach (Route::getRoutes() as $route) {
            if (! str_starts_with($route->uri(), 'api/v1') || in_array($route->getName(), self::PUBLIC_ROUTES, true)) {
                continue;
            }
            $uri = '/'.preg_replace('/\{[^}]+\}/', '1', $route->uri());
            $response = $this->json($route->methods()[0], $uri);
            $this->assertSame(401, $response->status(), "{$route->methods()[0]} {$uri} answered {$response->status()} to a guest");
            $checked++;
        }
        $this->assertGreaterThan(60, $checked);
    }

    public function test_strangers_cannot_reach_other_members_data(): void
    {
        $deal = Deal::factory()->create(['status' => DealStatus::Scheduled]);
        $address = Address::factory()->for($deal->buyer)->create();
        $chat = $deal->conversation->ulid;
        $this->actingAsMember(User::factory()->withVerifiedPhone()->create());

        foreach ([
            ['GET', "deals/{$deal->ulid}"], ['POST', "deals/{$deal->ulid}/accept"], ['POST', "deals/{$deal->ulid}/cancel"],
            ['POST', "deals/{$deal->ulid}/received"], ['POST', "deals/{$deal->ulid}/ship"], ['POST', "deals/{$deal->ulid}/pay"],
            ['POST', "deals/{$deal->ulid}/dispute", ['reason' => 'other']], ['POST', "deals/{$deal->ulid}/review", ['rating' => 1]],
            ['GET', "conversations/{$chat}"], ['GET', "conversations/{$chat}/messages"],
            ['POST', "conversations/{$chat}/messages", ['body' => 'hi']], ['POST', "conversations/{$chat}/read"],
            ['PUT', "me/addresses/{$address->ulid}", ['label' => 'Mine']], ['DELETE', "me/addresses/{$address->ulid}"],
            ['PUT', "items/{$deal->item->ulid}", ['title' => 'Taken over']], ['DELETE', "items/{$deal->item->ulid}"],
            ['PATCH', "items/{$deal->item->ulid}/status", ['status' => 'paused']],
        ] as $try) {
            $response = $this->json($try[0], '/api/v1/'.$try[1], $try[2] ?? []);
            $this->assertContains($response->status(), [403, 404], "{$try[0]} {$try[1]} answered {$response->status()} to a stranger");
        }
        $this->assertSame(DealStatus::Scheduled, $deal->refresh()->status);
    }

    public function test_members_cannot_promote_themselves(): void
    {
        $user = $this->actingAsMember(User::factory()->create());

        $this->putJson('/api/v1/me', ['name' => 'New Name', 'role' => 'admin', 'status' => 'active', 'phone_verified_at' => now(), 'id_verified_at' => now()])->assertOk();

        $user->refresh();
        $this->assertSame('New Name', $user->name);
        $this->assertSame(UserRole::Member, $user->role);
        $this->assertNull($user->phone_verified_at);
        $this->assertNull($user->id_verified_at);
    }

    public function test_exact_item_locations_and_private_fields_never_reach_other_members(): void
    {
        $item = Item::factory()->active()->create();
        $this->actingAsMember();

        $body = $this->getJson("/api/v1/items/{$item->ulid}")->assertOk()->getContent()
            .$this->getJson('/api/v1/items')->getContent()
            .$this->getJson("/api/v1/users/{$item->user->ulid}")->getContent();

        foreach (['exact_latitude', '30.0566', (string) $item->user->phone_e164, (string) $item->user->email, 'password'] as $private) {
            $this->assertStringNotContainsString($private, $body);
        }
    }

    public function test_no_stored_photo_keeps_its_gps_location(): void
    {
        Storage::fake('public');
        $member = $this->actingAsMember(User::factory()->withVerifiedPhone()->create());
        $chat = $this->postJson('/api/v1/items/'.Item::factory()->active()->create()->ulid.'/conversation')->json('data.id');
        $own = Item::factory()->active()->create(['user_id' => $member->id]);
        $json = ['Accept' => 'application/json'];

        $this->post("/api/v1/conversations/{$chat}/messages", ['photo' => $this->photoWithGps()], $json)->assertCreated();
        $this->post("/api/v1/items/{$own->ulid}/photos", ['photo' => $this->photoWithGps()], $json)->assertCreated();
        $this->post('/api/v1/me/avatar', ['avatar' => $this->photoWithGps()], $json)->assertOk();

        $files = Storage::disk('public')->allFiles();
        $this->assertGreaterThanOrEqual(6, count($files));
        foreach ($files as $file) {
            $this->assertFalse(str_contains((string) Storage::disk('public')->get($file), 'Exif'), "{$file} kept its metadata");
        }
        $sent = Message::query()->latest('id')->firstOrFail()->getFirstMedia('photo');
        $this->assertGreaterThanOrEqual(600, getimagesize($sent->getPath())[0], 'the picture itself is intact');
    }

    public function test_huge_chat_photos_are_refused_before_they_are_opened(): void
    {
        $item = Item::factory()->active()->create();
        $this->actingAsMember(User::factory()->withVerifiedPhone()->create());
        $chat = $this->postJson("/api/v1/items/{$item->ulid}/conversation")->json('data.id');
        // A tiny file that claims to be 30000 pixels wide.
        $header = pack('N', 13).'IHDR'.pack('NN', 30000, 30000)."\x08\x02\0\0\0";
        $path = tempnam(sys_get_temp_dir(), 'png');
        file_put_contents($path, "\x89PNG\r\n\x1a\n".$header.pack('N', crc32(substr($header, 4))));

        $this->post("/api/v1/conversations/{$chat}/messages", ['photo' => new UploadedFile($path, 'bomb.png', 'image/png', null, true)], ['Accept' => 'application/json'])
            ->assertStatus(422)->assertJsonValidationErrors('photo');
    }

    public function test_scripts_disguised_as_photos_are_refused(): void
    {
        Storage::fake('public');
        $item = Item::factory()->active()->create();
        $this->actingAsMember($item->user);

        foreach ([UploadedFile::fake()->createWithContent('shell.php.jpg', '<?php system($_GET[0]);'), UploadedFile::fake()->createWithContent('x.svg', '<svg onload="alert(1)"/>')] as $file) {
            $this->post("/api/v1/items/{$item->ulid}/photos", ['photo' => $file], ['Accept' => 'application/json'])->assertStatus(422);
            $this->post('/api/v1/me/avatar', ['avatar' => $file], ['Accept' => 'application/json'])->assertStatus(422);
        }
    }

    public function test_phone_numbers_in_an_offer_message_wait_for_acceptance_too(): void
    {
        $item = Item::factory()->active()->create(['negotiable' => true]);
        $buyer = User::factory()->withVerifiedPhone()->create();
        $this->actingAsMember($buyer);
        $id = $this->postJson("/api/v1/items/{$item->ulid}/deals", ['kind' => 'purchase', 'message' => 'Call 0100 123 4567'])->json('data.id');

        $this->actingAsMember($item->user);
        $this->getJson("/api/v1/deals/{$id}")->assertJsonPath('data.message', 'Call '.ContactMasker::MASK);
        $this->postJson("/api/v1/deals/{$id}/accept")->assertOk()->assertJsonPath('data.message', 'Call 0100 123 4567');
    }

    public function test_sign_in_does_the_same_work_for_unknown_emails(): void
    {
        $real = app(Hasher::class);
        Hash::shouldReceive('check')->once()->andReturnUsing(fn (string $plain, string $hash): bool => $real->check($plain, $hash));
        Hash::makePartial();

        $this->postJson('/api/v1/auth/login', ['email' => 'nobody@example.com', 'password' => 'whatever-1'])->assertStatus(422);
    }

    public function test_one_address_cannot_try_many_accounts(): void
    {
        $last = 0;
        for ($i = 0; $i < 31; $i++) {
            $last = $this->postJson('/api/v1/auth/login', ['email' => "user{$i}@example.com", 'password' => 'guess-123'])->status();
        }

        $this->assertSame(429, $last);
    }

    public function test_injection_attempts_in_search_are_treated_as_text(): void
    {
        Item::factory()->active()->create();
        foreach (["' OR 1=1 -- ", '%', '\\', '"><script>', '); DROP TABLE items; --'] as $attack) {
            $this->getJson('/api/v1/items?q='.urlencode($attack))->assertOk();
            $this->getJson('/api/v1/search/suggestions?q='.urlencode($attack))->assertOk();
        }
        $this->getJson('/api/v1/items?sort='.urlencode('id;DROP TABLE items'))->assertStatus(422);
        $this->assertGreaterThanOrEqual(400, $this->getJson('/api/v1/items?cursor=bm90LWEtY3Vyc29y')->status());
        $this->assertSame(1, Item::query()->count());
    }

    public function test_sign_up_answers_kept_for_retries_are_encrypted(): void
    {
        config(['cache.default' => 'database']);
        Cache::forgetDriver();
        $this->withHeader('Idempotency-Key', 'retry-key-1')->postJson('/api/v1/auth/register', [
            'name' => 'Mariam', 'email' => 'mariam@example.com', 'password' => 'Str0ng-pass-1', 'password_confirmation' => 'Str0ng-pass-1',
        ])->assertSuccessful();

        $stored = DB::table('cache')->pluck('value')->implode('');
        $this->assertStringNotContainsString('access_token', $stored);
    }

    public function test_an_account_with_money_or_a_deal_in_progress_cannot_be_deleted_yet(): void
    {
        $deal = Deal::factory()->create(['status' => DealStatus::Shipped]);
        $this->actingAsMember($deal->buyer);
        $this->deleteJson('/api/v1/me', ['confirm' => true, 'password' => 'password'])->assertStatus(409)->assertJsonPath('code', 'deals_in_progress');

        $seller = User::factory()->create();
        $ledger = app(Ledger::class);
        $wallet = $ledger->wallet($seller, 'EGP');
        $ledger->post('test', 'k1', null, 'EGP', [[Ledger::BANK, 5000, 0], [$wallet, 0, 5000]]);
        $this->actingAsMember($seller);
        $this->deleteJson('/api/v1/me', ['confirm' => true, 'password' => 'password'])->assertStatus(409)->assertJsonPath('code', 'wallet_not_empty');
        $this->assertNotSoftDeleted($seller);
    }

    public function test_deleting_an_account_stops_notifications_and_removes_data_copies(): void
    {
        Storage::fake('local');
        Storage::disk('local')->put('exports/1.json', '{}');
        $user = $this->actingAsMember();
        DeviceToken::query()->create(['user_id' => $user->id, 'token' => 't', 'token_hash' => hash('sha256', 't'), 'platform' => 'android']);
        DataExport::query()->create(['user_id' => $user->id, 'status' => 'ready', 'path' => 'exports/1.json', 'expires_at' => now()->addDay()]);

        $this->deleteJson('/api/v1/me', ['confirm' => true, 'password' => 'password'])->assertOk();

        $this->assertSame(0, DeviceToken::query()->count());
        $this->assertSame(0, DataExport::query()->count());
        Storage::disk('local')->assertMissing('exports/1.json');
    }

    public function test_client_addresses_are_only_taken_from_trusted_proxies(): void
    {
        Route::get('/api/v1/_ip', fn () => request()->ip());

        $this->withHeader('X-Forwarded-For', '203.0.113.9')->get('/api/v1/_ip')->assertSee('127.0.0.1');
    }

    public function test_staff_can_change_their_one_time_password(): void
    {
        $admin = User::factory()->create();
        $admin->forceFill(['role' => UserRole::Admin])->save();

        $this->get('/admin/profile')->assertRedirect();
        $this->actingAs($admin, 'web')->get('/admin/profile')->assertOk();
    }

    public function test_other_websites_cannot_call_the_api_from_a_browser(): void
    {
        $this->withHeader('Origin', 'https://evil.example')->getJson('/api/v1/config')
            ->assertOk()
            ->assertHeaderMissing('Access-Control-Allow-Origin');
    }

    /**
     * A normal JPEG with an EXIF block added right after its first marker.
     */
    private function photoWithGps(): UploadedFile
    {
        $photo = UploadedFile::fake()->image('home.jpg', 600, 600);
        $jpeg = (string) file_get_contents($photo->getRealPath());
        // Little-endian TIFF: one IFD entry (0x8825) pointing at the GPS data.
        $exif = "Exif\0\0II*\0\x08\0\0\0\x01\0\x25\x88\x04\0\x01\0\0\0\x1a\0\0\0\0\0\0\0\0\0\0\0\0\0";
        $file = tempnam(sys_get_temp_dir(), 'gps').'.jpg';
        file_put_contents($file, substr($jpeg, 0, 2)."\xFF\xE1".pack('n', strlen($exif) + 2).$exif.substr($jpeg, 2));

        return new UploadedFile($file, 'home.jpg', 'image/jpeg', null, true);
    }
}
