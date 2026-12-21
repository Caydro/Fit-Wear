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
        Schema::create('cities', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 80)->unique();
            $table->string('name_en', 120);
            $table->string('name_ar', 120);
            $table->string('governorate_en', 120);
            $table->string('governorate_ar', 120);
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->boolean('is_active')->default(true);
            $table->unsignedSmallInteger('sort')->default(0);
            $table->timestamps();

            $table->index(['is_active', 'sort']);
        });

        Schema::create('size_systems', function (Blueprint $table) {
            $table->id();
            $table->string('code', 40)->unique();
            $table->string('name_en', 120);
            $table->string('name_ar', 120);
            $table->unsignedSmallInteger('sort')->default(0);
            $table->timestamps();
        });

        Schema::create('size_values', function (Blueprint $table) {
            $table->id();
            $table->foreignId('size_system_id')->constrained()->cascadeOnDelete();
            $table->string('value', 20);
            $table->string('label_en', 60);
            $table->string('label_ar', 60);
            $table->json('conversions')->nullable();
            $table->unsignedSmallInteger('sort')->default(0);
            $table->timestamps();

            $table->unique(['size_system_id', 'value']);
        });

        Schema::create('categories', function (Blueprint $table) {
            $table->id();
            $table->foreignId('parent_id')->nullable()->constrained('categories')->restrictOnDelete();
            $table->string('slug', 80)->unique();
            $table->string('name_en', 120);
            $table->string('name_ar', 120);
            $table->json('audiences');
            $table->boolean('is_active')->default(true);
            $table->unsignedSmallInteger('sort')->default(0);
            $table->timestamps();

            $table->index(['parent_id', 'is_active', 'sort']);
        });

        Schema::create('category_size_system', function (Blueprint $table) {
            $table->foreignId('category_id')->constrained()->cascadeOnDelete();
            $table->foreignId('size_system_id')->constrained()->cascadeOnDelete();
            $table->primary(['category_id', 'size_system_id']);
        });

        Schema::create('materials', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 60)->unique();
            $table->string('name_en', 120);
            $table->string('name_ar', 120);
            $table->boolean('is_active')->default(true);
            $table->unsignedSmallInteger('sort')->default(0);
            $table->timestamps();
        });

        Schema::create('colors', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 60)->unique();
            $table->string('name_en', 120);
            $table->string('name_ar', 120);
            $table->char('hex', 7);
            $table->boolean('is_active')->default(true);
            $table->unsignedSmallInteger('sort')->default(0);
            $table->timestamps();
        });

        Schema::create('tags', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 60)->unique();
            $table->string('group', 20)->index();
            $table->string('name_en', 120);
            $table->string('name_ar', 120);
            $table->boolean('is_active')->default(true);
            $table->unsignedSmallInteger('sort')->default(0);
            $table->timestamps();
        });

        Schema::create('brands', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 120)->unique();
            $table->string('name', 120)->index();
            $table->string('name_ar', 120)->nullable();
            $table->boolean('is_local')->default(false)->index();
            $table->boolean('is_approved')->default(true);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('brands');
        Schema::dropIfExists('tags');
        Schema::dropIfExists('colors');
        Schema::dropIfExists('materials');
        Schema::dropIfExists('category_size_system');
        Schema::dropIfExists('categories');
        Schema::dropIfExists('size_values');
        Schema::dropIfExists('size_systems');
        Schema::dropIfExists('cities');
    }
};
