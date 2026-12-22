<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->string('role', 20)->default('member')->after('status')->index();
        });

        Schema::table('items', function (Blueprint $table): void {
            // Why an item is held for review or hidden; shown to its owner.
            $table->string('moderation_note', 300)->nullable()->after('status');
        });

        Schema::create('reports', function (Blueprint $table): void {
            $table->id();
            $table->ulid()->unique();
            $table->foreignId('reporter_id')->constrained('users')->cascadeOnDelete();
            $table->string('target_type', 20);
            $table->unsignedBigInteger('target_id');
            $table->string('reason', 30);
            $table->text('details')->nullable();
            $table->string('status', 20)->default('open');
            $table->foreignId('handled_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('handled_at')->nullable();
            $table->string('resolution', 300)->nullable();
            $table->timestamps();
            $table->index(['status', 'created_at']);
            $table->index(['target_type', 'target_id']);
        });

        Schema::create('admin_audit_logs', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('admin_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('action', 60);
            $table->nullableMorphs('subject');
            $table->json('before')->nullable();
            $table->json('after')->nullable();
            $table->string('ip', 45)->nullable();
            $table->timestamp('created_at')->useCurrent();
            $table->index(['action', 'created_at']);
        });

        Schema::create('reconciliation_runs', function (Blueprint $table): void {
            $table->id();
            $table->string('status', 10);
            $table->json('issues');
            $table->json('totals');
            $table->timestamp('created_at')->useCurrent();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reconciliation_runs');
        Schema::dropIfExists('admin_audit_logs');
        Schema::dropIfExists('reports');
        Schema::table('items', fn (Blueprint $table) => $table->dropColumn('moderation_note'));
        Schema::table('users', fn (Blueprint $table) => $table->dropColumn('role'));
    }
};
