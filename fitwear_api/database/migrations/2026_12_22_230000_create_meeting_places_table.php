<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('meeting_places', function (Blueprint $table): void {
            $table->id();
            $table->ulid()->unique();
            $table->foreignId('conversation_id')->constrained()->cascadeOnDelete();
            $table->foreignId('proposed_by')->constrained('users')->cascadeOnDelete();
            $table->string('status', 10);
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->string('name', 120)->nullable();
            $table->string('address', 255)->nullable();
            $table->timestamp('accepted_at')->nullable();
            $table->timestamps();
            $table->index(['conversation_id', 'status']);
        });

        Schema::table('messages', function (Blueprint $table): void {
            $table->foreignId('meeting_place_id')->nullable()->after('deal_id')->constrained()->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('messages', function (Blueprint $table): void {
            $table->dropConstrainedForeignId('meeting_place_id');
        });
        Schema::dropIfExists('meeting_places');
    }
};
