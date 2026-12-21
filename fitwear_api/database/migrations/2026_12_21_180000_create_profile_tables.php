<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('user_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->string('bio', 300)->nullable();
            $table->foreignId('city_id')->nullable()->constrained()->nullOnDelete();
            // Reputation figures are cached here and recalculated by later milestones.
            $table->unsignedInteger('response_time_minutes')->nullable();
            $table->decimal('rating_avg', 3, 2)->default(0);
            $table->unsignedInteger('rating_count')->default(0);
            $table->unsignedInteger('completed_deals_count')->default(0);
            $table->timestamps();
        });

        Schema::create('user_sizes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('size_value_id')->constrained()->cascadeOnDelete();
            $table->string('audience', 20);
            $table->timestamps();

            $table->unique(['user_id', 'size_value_id', 'audience']);
        });

        Schema::create('addresses', function (Blueprint $table) {
            $table->id();
            $table->ulid('ulid')->unique();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('label', 40);
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->foreignId('city_id')->nullable()->constrained()->nullOnDelete();
            $table->string('area', 120)->nullable();
            $table->string('address_line', 200)->nullable();
            $table->boolean('is_default')->default(false);
            $table->timestamps();

            $table->index(['user_id', 'is_default']);
        });

        Schema::create('social_accounts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('provider', 20);
            $table->string('provider_user_id', 191);
            $table->string('email')->nullable();
            $table->timestamps();

            $table->unique(['provider', 'provider_user_id']);
        });

        Schema::create('legal_documents', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 60);
            $table->string('locale', 5);
            $table->unsignedInteger('version');
            $table->string('title', 160);
            $table->longText('body');
            $table->timestamp('published_at')->nullable();
            $table->timestamps();

            $table->unique(['slug', 'locale', 'version']);
        });

        Schema::create('user_consents', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('document_slug', 60);
            $table->unsignedInteger('version');
            $table->timestamp('accepted_at');
            $table->string('ip', 45)->nullable();
            $table->timestamps();

            $table->unique(['user_id', 'document_slug', 'version']);
        });

        Schema::create('data_exports', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('status', 20)->default('pending');
            $table->string('path')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('data_exports');
        Schema::dropIfExists('user_consents');
        Schema::dropIfExists('legal_documents');
        Schema::dropIfExists('social_accounts');
        Schema::dropIfExists('addresses');
        Schema::dropIfExists('user_sizes');
        Schema::dropIfExists('user_profiles');
    }
};
