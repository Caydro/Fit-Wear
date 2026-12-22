<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Double-entry ledger: balances are always derived from entries, never stored.
        Schema::create('ledger_accounts', function (Blueprint $table): void {
            $table->id();
            $table->string('code', 80)->unique();
            $table->string('type', 10);
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete();
            $table->char('currency', 3);
            $table->timestamps();
        });

        Schema::create('ledger_transactions', function (Blueprint $table): void {
            $table->id();
            $table->ulid()->unique();
            $table->string('type', 30);
            $table->string('idempotency_key', 120)->unique();
            $table->nullableMorphs('reference');
            $table->string('description', 255)->nullable();
            $table->timestamp('created_at')->useCurrent();
            $table->index(['type', 'created_at']);
        });

        Schema::create('ledger_entries', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('transaction_id')->constrained('ledger_transactions')->cascadeOnDelete();
            $table->foreignId('account_id')->constrained('ledger_accounts');
            $table->unsignedBigInteger('debit_minor')->default(0);
            $table->unsignedBigInteger('credit_minor')->default(0);
            $table->timestamp('created_at')->useCurrent();
            $table->index(['account_id', 'id']);
        });

        Schema::create('payments', function (Blueprint $table): void {
            $table->id();
            $table->ulid()->unique();
            $table->foreignId('deal_id')->constrained()->cascadeOnDelete();
            $table->foreignId('payer_id')->constrained('users');
            $table->foreignId('payee_id')->constrained('users');
            $table->string('gateway', 20);
            $table->string('status', 20);
            $table->char('currency', 3);
            $table->unsignedBigInteger('item_minor')->default(0);
            $table->unsignedBigInteger('top_up_minor')->default(0);
            $table->unsignedBigInteger('protection_fee_minor')->default(0);
            $table->unsignedBigInteger('protection_vat_minor')->default(0);
            $table->unsignedBigInteger('total_minor');
            $table->unsignedBigInteger('refunded_minor')->default(0);
            $table->string('gateway_reference', 120)->nullable();
            $table->string('gateway_transaction_id', 120)->nullable();
            $table->text('checkout_url')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->timestamp('failed_at')->nullable();
            $table->timestamp('released_at')->nullable();
            $table->timestamps();
            $table->unique(['gateway', 'gateway_transaction_id']);
            $table->index(['deal_id', 'status']);
            $table->index(['payee_id', 'status']);
        });

        Schema::create('payment_webhooks', function (Blueprint $table): void {
            $table->id();
            $table->string('gateway', 20);
            $table->string('event_key', 160)->unique();
            $table->json('payload');
            $table->boolean('signature_valid');
            $table->timestamp('processed_at')->nullable();
            $table->timestamp('created_at')->useCurrent();
        });

        Schema::create('refunds', function (Blueprint $table): void {
            $table->id();
            $table->ulid()->unique();
            $table->foreignId('payment_id')->constrained()->cascadeOnDelete();
            $table->unsignedBigInteger('amount_minor');
            $table->string('reason', 300)->nullable();
            $table->string('status', 20);
            $table->string('gateway_reference', 120)->nullable();
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });

        Schema::create('payouts', function (Blueprint $table): void {
            $table->id();
            $table->ulid()->unique();
            $table->foreignId('user_id')->constrained();
            $table->unsignedBigInteger('amount_minor');
            $table->unsignedBigInteger('fee_minor');
            $table->char('currency', 3);
            $table->string('method', 20);
            // Bank or wallet details, encrypted at rest.
            $table->text('destination');
            $table->string('status', 20);
            $table->foreignId('reviewed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->string('reference', 120)->nullable();
            $table->string('note', 300)->nullable();
            $table->timestamps();
            $table->index(['user_id', 'status']);
            $table->index('status');
        });

        Schema::create('invoice_sequences', function (Blueprint $table): void {
            $table->unsignedSmallInteger('year')->primary();
            $table->unsignedInteger('last_number')->default(0);
        });

        Schema::create('invoices', function (Blueprint $table): void {
            $table->id();
            $table->string('number', 30)->unique();
            $table->string('type', 20);
            $table->foreignId('user_id')->constrained();
            $table->foreignId('payment_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('deal_id')->nullable()->constrained()->nullOnDelete();
            $table->char('currency', 3);
            $table->json('lines');
            $table->unsignedBigInteger('subtotal_minor');
            $table->unsignedBigInteger('vat_minor');
            $table->unsignedBigInteger('total_minor');
            $table->timestamp('issued_at');
            $table->index(['user_id', 'id']);
        });

        Schema::create('disputes', function (Blueprint $table): void {
            $table->id();
            $table->ulid()->unique();
            $table->foreignId('deal_id')->constrained()->cascadeOnDelete();
            $table->foreignId('opened_by')->constrained('users');
            $table->string('reason', 30);
            $table->text('details')->nullable();
            $table->string('status', 20);
            // The deal status to return to if the dispute is withdrawn.
            $table->string('previous_deal_status', 20);
            $table->text('resolution_note')->nullable();
            $table->unsignedBigInteger('refund_minor')->nullable();
            $table->foreignId('resolved_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('resolved_at')->nullable();
            $table->timestamps();
            $table->index(['status', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('disputes');
        Schema::dropIfExists('invoices');
        Schema::dropIfExists('invoice_sequences');
        Schema::dropIfExists('payouts');
        Schema::dropIfExists('refunds');
        Schema::dropIfExists('payment_webhooks');
        Schema::dropIfExists('payments');
        Schema::dropIfExists('ledger_entries');
        Schema::dropIfExists('ledger_transactions');
        Schema::dropIfExists('ledger_accounts');
    }
};
