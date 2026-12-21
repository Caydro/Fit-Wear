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
        Schema::create('items', function (Blueprint $table) {
            $table->id();
            $table->ulid('ulid')->unique();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('status', 20)->default('draft');

            $table->foreignId('category_id')->nullable()->constrained()->restrictOnDelete();
            $table->foreignId('brand_id')->nullable()->constrained()->nullOnDelete();
            $table->string('brand_other', 80)->nullable();
            $table->string('title', 80)->nullable();
            $table->text('description')->nullable();
            $table->string('audience', 20)->nullable();
            $table->string('condition', 30)->nullable();
            $table->foreignId('size_value_id')->nullable()->constrained()->restrictOnDelete();
            $table->string('material_other', 60)->nullable();
            // Optional fit measurements in millimetres: chest, waist, length, sleeve, inseam, foot_length.
            $table->json('measurements')->nullable();

            $table->string('deal_type', 20)->nullable();
            $table->unsignedBigInteger('price_minor')->nullable();
            $table->char('currency', 3)->default('EGP');
            $table->boolean('negotiable')->default(false);
            $table->boolean('allow_cash_meetup')->default(true);
            $table->string('wanted_text', 300)->nullable();
            $table->json('wanted_category_ids')->nullable();
            $table->json('wanted_size_value_ids')->nullable();

            // Exact point is private (owner and server only). Everyone else gets the public point,
            // fixed once per location and moved a few hundred metres at random.
            $table->decimal('exact_latitude', 10, 7)->nullable();
            $table->decimal('exact_longitude', 10, 7)->nullable();
            $table->decimal('public_latitude', 10, 7)->nullable();
            $table->decimal('public_longitude', 10, 7)->nullable();
            $table->foreignId('city_id')->nullable()->constrained()->nullOnDelete();
            $table->string('area', 120)->nullable();
            $table->boolean('delivery_meetup')->default(true);
            $table->boolean('delivery_shipping')->default(false);
            $table->string('shipping_paid_by', 10)->nullable();

            $table->unsignedInteger('views_count')->default(0);
            $table->unsignedInteger('favorites_count')->default(0);
            $table->timestamp('published_at')->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->index(['user_id', 'status']);
            $table->index(['status', 'category_id']);
            $table->index(['status', 'price_minor']);
            $table->index(['status', 'published_at']);
            $table->index('city_id');
        });

        Schema::create('item_material', function (Blueprint $table) {
            $table->foreignId('item_id')->constrained()->cascadeOnDelete();
            $table->foreignId('material_id')->constrained()->cascadeOnDelete();
            $table->primary(['item_id', 'material_id']);
        });

        Schema::create('color_item', function (Blueprint $table) {
            $table->foreignId('item_id')->constrained()->cascadeOnDelete();
            $table->foreignId('color_id')->constrained()->cascadeOnDelete();
            $table->primary(['item_id', 'color_id']);
        });

        Schema::create('item_tag', function (Blueprint $table) {
            $table->foreignId('item_id')->constrained()->cascadeOnDelete();
            $table->foreignId('tag_id')->constrained()->cascadeOnDelete();
            $table->primary(['item_id', 'tag_id']);
        });

        Schema::create('item_views', function (Blueprint $table) {
            $table->id();
            $table->foreignId('item_id')->constrained()->cascadeOnDelete();
            $table->char('viewer_hash', 64);
            $table->date('viewed_on');

            $table->unique(['item_id', 'viewer_hash', 'viewed_on']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('item_views');
        Schema::dropIfExists('item_tag');
        Schema::dropIfExists('color_item');
        Schema::dropIfExists('item_material');
        Schema::dropIfExists('items');
    }
};
