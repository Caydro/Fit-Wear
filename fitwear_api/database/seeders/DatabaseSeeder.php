<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

/**
 * Fills a new database with what the app can't work without.
 */
class DatabaseSeeder extends Seeder
{
    /**
     * Seed reference data. Every seeder is idempotent, so this is safe to run in production.
     */
    public function run(): void
    {
        $this->call([
            SizeSystemSeeder::class,
            CatalogSeeder::class,
            ReferenceDataSeeder::class,
            LegalDocumentSeeder::class,
        ]);
    }
}
