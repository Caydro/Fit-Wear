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
        Schema::create('favorites', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('item_id')->constrained()->cascadeOnDelete();
            $table->timestamp('created_at')->nullable();

            $table->unique(['user_id', 'item_id']);
            $table->index('item_id');
        });

        Schema::create('saved_searches', function (Blueprint $table) {
            $table->id();
            $table->ulid('ulid')->unique();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('name', 80);
            $table->json('filters');
            $table->boolean('alert_enabled')->default(true);
            $table->timestamp('last_checked_at')->nullable();
            $table->timestamps();

            $table->index(['alert_enabled', 'last_checked_at']);
        });

        // Bounding-box prefilter for "near me": coordinates of live items.
        Schema::table('items', function (Blueprint $table) {
            $table->index(['status', 'public_latitude', 'public_longitude'], 'items_status_public_point_index');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('items', function (Blueprint $table) {
            $table->dropIndex('items_status_public_point_index');
        });
        Schema::dropIfExists('saved_searches');
        Schema::dropIfExists('favorites');
    }
};
