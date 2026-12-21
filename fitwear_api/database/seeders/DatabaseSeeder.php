<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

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
