<?php

namespace Tests\Feature\Admin;

use App\Enums\FeeKey;
use App\Enums\ItemStatus;
use App\Enums\ReportStatus;
use App\Enums\UserRole;
use App\Enums\UserStatus;
use App\Exceptions\ApiException;
use App\Models\AdminAuditLog;
use App\Models\Deal;
use App\Models\Item;
use App\Models\Payment;
use App\Models\Report;
use App\Models\User;
use App\Services\Admin\AdminActions;
use App\Services\Admin\ReconciliationService;
use App\Services\Legal\ConsentService;
use App\Services\Settings\FeeSettings;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\Concerns\ActsAsMember;
use Tests\TestCase;

class AdminSafetyTest extends TestCase
{
    use ActsAsMember, RefreshDatabase;

    private function staff(UserRole $role): User
    {
        $user = User::factory()->create(['password' => 'secret-password-123']);
        $user->forceFill(['role' => $role])->save();

        return $user;
    }

    public function test_only_staff_open_the_panel_and_money_screens_are_admin_only(): void
    {
        $this->actingAs(User::factory()->create(['password' => 'x-password-1']))->get('/admin')->assertForbidden();

        $moderator = $this->staff(UserRole::Moderator);
        $this->actingAs($moderator)->get('/admin')->assertOk();
        $this->get('/admin/users')->assertOk();
        $this->get('/admin/items')->assertOk();
        $this->get('/admin/reports')->assertOk();
        $this->get('/admin/payouts')->assertForbidden();
        $this->get('/admin/money-settings')->assertForbidden();

        $admin = $this->staff(UserRole::Admin);
        // A new person signing in starts a new session.
        $this->flushSession();
        $this->app['auth']->forgetGuards();
        $this->actingAs($admin);
        foreach (['/admin', '/admin/disputes', '/admin/payouts', '/admin/payments', '/admin/audit-logs', '/admin/money-settings'] as $path) {
            $this->get($path)->assertOk();
        }
    }

    public function test_suspending_a_member_signs_them_out_and_is_audited(): void
    {
        $member = User::factory()->create();
        $this->actingAsMember($member);
        $this->getJson('/api/v1/me')->assertOk();

        app(AdminActions::class)->setUserStatus($this->staff(UserRole::Moderator), $member, UserStatus::Suspended, 'Scam reports');

        $this->app['auth']->forgetGuards();
        $this->getJson('/api/v1/me')->assertUnauthorized();
        $log = AdminAuditLog::query()->where('action', 'user.status')->firstOrFail();
        $this->assertSame('active', $log->before['status']);
        $this->assertSame('suspended', $log->after['status']);
    }

    public function test_moderators_cannot_touch_money_or_staff(): void
    {
        $moderator = $this->staff(UserRole::Moderator);
        $actions = app(AdminActions::class);

        $this->expectException(ApiException::class);
        $actions->setFee($moderator, FeeKey::CommissionRateBps, 1);
    }

    public function test_fee_changes_start_a_new_version_and_reach_the_config(): void
    {
        $admin = $this->staff(UserRole::Admin);
        app(AdminActions::class)->setFee($admin, FeeKey::CommissionRateBps, 800);

        $this->assertSame(800, app(FeeSettings::class)->current()[FeeKey::CommissionRateBps->value]);
        $this->getJson('/api/v1/config')->assertJsonPath('data.fees.commission_rate_bps', 800);
        $this->assertSame(1, AdminAuditLog::query()->where('action', 'fee.set')->count());
    }

    public function test_three_reports_hide_an_item_until_a_moderator_decides(): void
    {
        $item = Item::factory()->active()->create();
        foreach (range(1, 3) as $i) {
            $this->actingAsMember(User::factory()->create());
            $this->postJson('/api/v1/reports', ['target_type' => 'item', 'target_id' => $item->ulid, 'reason' => 'fake_item'])->assertCreated();
            // A repeat by the same member doesn't count twice.
            $this->postJson('/api/v1/reports', ['target_type' => 'item', 'target_id' => $item->ulid, 'reason' => 'fake_item'])->assertCreated();
        }

        $this->assertSame(3, Report::query()->count());
        $this->assertSame(ItemStatus::Hidden, $item->refresh()->status);

        $moderator = $this->staff(UserRole::Moderator);
        app(AdminActions::class)->setItemStatus($moderator, $item, ItemStatus::Active);
        app(AdminActions::class)->resolveReport($moderator, Report::query()->first(), ReportStatus::Dismissed, 'Genuine item');
        $this->assertSame(ItemStatus::Active, $item->refresh()->status);
        $this->assertNull($item->moderation_note);
    }

    public function test_members_cannot_report_themselves_or_messages_from_other_chats(): void
    {
        $item = Item::factory()->active()->create();
        $this->actingAsMember($item->user);
        $this->postJson('/api/v1/reports', ['target_type' => 'item', 'target_id' => $item->ulid, 'reason' => 'spam'])->assertStatus(422);
        $this->postJson('/api/v1/reports', ['target_type' => 'user', 'target_id' => $item->user->ulid, 'reason' => 'spam'])->assertStatus(422);

        $buyer = User::factory()->withVerifiedPhone()->create();
        $this->actingAsMember($buyer);
        $chat = $this->postJson("/api/v1/items/{$item->ulid}/conversation")->json('data.id');
        $messageId = $this->postJson("/api/v1/conversations/{$chat}/messages", ['body' => 'rude words'])->json('data.id');

        $this->actingAsMember(User::factory()->create());
        $this->postJson('/api/v1/reports', ['target_type' => 'message', 'target_id' => $messageId, 'reason' => 'offensive'])->assertNotFound();
        $this->actingAsMember($item->user);
        $this->postJson('/api/v1/reports', ['target_type' => 'message', 'target_id' => $messageId, 'reason' => 'offensive'])->assertCreated();
    }

    public function test_new_accounts_with_banned_words_or_reused_photos_wait_for_review(): void
    {
        Storage::fake('public');
        config(['fitwear.moderation.banned_words' => ['first copy']]);

        $newMember = User::factory()->withVerifiedPhone()->create();
        $this->actingAsMember($newMember);
        app(ConsentService::class)->accept($newMember, [['slug' => 'terms', 'version' => 1], ['slug' => 'privacy', 'version' => 1]], null);
        $flagged = Item::factory()->draft()->for($newMember)->create(['title' => 'Nike hoodie first copy']);
        $flagged->addMedia(UploadedFile::fake()->image('a.jpg'))->toMediaCollection('photos');
        $this->postJson("/api/v1/items/{$flagged->ulid}/publish")->assertOk()->assertJsonPath('data.status', 'pending_review');
        $this->assertSame('banned_words', $flagged->refresh()->moderation_note);

        $veteran = User::factory()->withVerifiedPhone()->create(['created_at' => now()->subMonths(3)]);
        $this->actingAsMember($veteran);
        app(ConsentService::class)->accept($veteran, [['slug' => 'terms', 'version' => 1], ['slug' => 'privacy', 'version' => 1]], null);
        $fine = Item::factory()->draft()->for($veteran)->create(['title' => 'Nike hoodie first copy']);
        $fine->addMedia(UploadedFile::fake()->image('b.jpg'))->toMediaCollection('photos');
        $this->postJson("/api/v1/items/{$fine->ulid}/publish")->assertOk()->assertJsonPath('data.status', 'active');
    }

    public function test_reconciliation_flags_a_payment_the_ledger_never_saw(): void
    {
        $service = app(ReconciliationService::class);
        $this->assertSame('ok', $service->run()->status);

        $deal = Deal::factory()->create();
        Payment::query()->create([
            'deal_id' => $deal->id, 'payer_id' => $deal->buyer_id, 'payee_id' => $deal->seller_id, 'gateway' => 'fake',
            'status' => 'paid', 'currency' => 'EGP', 'item_minor' => 1000, 'total_minor' => 1000, 'paid_at' => now(),
        ]);

        $run = $service->run();
        $this->assertSame('issues', $run->status);
        $this->assertContains('paid_without_capture', array_column($run->issues, 'check'));
        $this->assertContains('escrow_vs_payments', array_column($run->issues, 'check'));
        $this->artisan('ledger:reconcile')->assertFailed();
    }

    public function test_staff_accounts_are_created_from_the_command_line(): void
    {
        $this->artisan('staff:create', ['email' => 'Ops@FitWear.app', 'name' => 'Ops', '--role' => 'moderator'])->assertSuccessful();

        $user = User::query()->where('email', 'ops@fitwear.app')->firstOrFail();
        $this->assertSame(UserRole::Moderator, $user->role);
        $this->assertNotNull($user->password);
        $this->artisan('staff:create', ['email' => 'x@y.z', 'name' => 'X', '--role' => 'member'])->assertExitCode(2);
    }
}
