<?php

namespace Database\Seeders;

use App\Models\SizeSystem;
use App\Models\SizeValue;
use Illuminate\Database\Seeder;

/**
 * Size systems and their values. Shoe UK/US numbers are approximate conversions shown next to
 * EU sizes (they vary by brand), and are only given for adult sizes (EU 35 and up).
 */
class SizeSystemSeeder extends Seeder
{
    /**
     * All sizes for clothes and shoes. Safe to run again.
     */
    public function run(): void
    {
        $systems = [
            'letter' => ['Letter (S, M, L)', 'حروف (S, M, L)', $this->letterSizes()],
            'eu_numeric' => ['EU number', 'مقاس أوروبي رقمي', $this->euNumericSizes()],
            'waist_length' => ['Waist × length', 'الخصر × الطول', $this->waistLengthSizes()],
            'shoe_eu' => ['Shoes (EU)', 'أحذية (مقاس أوروبي)', $this->shoeSizes()],
            'kids_age' => ['Kids (age)', 'أطفال (حسب السن)', $this->kidsAgeSizes()],
        ];

        $sort = 0;

        foreach ($systems as $code => [$en, $ar, $values]) {
            $system = SizeSystem::query()->updateOrCreate(['code' => $code], ['name_en' => $en, 'name_ar' => $ar, 'sort' => $sort++]);

            foreach ($values as $valueSort => $value) {
                SizeValue::query()->updateOrCreate(
                    ['size_system_id' => $system->id, 'value' => $value['value']],
                    [
                        'label_en' => $value['en'],
                        'label_ar' => $value['ar'],
                        'conversions' => $value['conversions'] ?? null,
                        'sort' => $valueSort,
                    ],
                );
            }
        }
    }

    /**
     * @return list<array{value: string, en: string, ar: string}>
     */
    private function letterSizes(): array
    {
        $sizes = array_map(
            fn (string $size): array => ['value' => $size, 'en' => $size, 'ar' => $size],
            ['XXS', 'XS', 'S', 'M', 'L', 'XL', 'XXL', '3XL', '4XL', '5XL'],
        );
        $sizes[] = ['value' => 'ONE_SIZE', 'en' => 'One size', 'ar' => 'مقاس واحد'];

        return $sizes;
    }

    /**
     * @return list<array{value: string, en: string, ar: string}>
     */
    private function euNumericSizes(): array
    {
        return array_map(
            fn (int $size): array => ['value' => (string) $size, 'en' => 'EU '.$size, 'ar' => 'EU '.$size],
            range(32, 60, 2),
        );
    }

    /**
     * @return list<array{value: string, en: string, ar: string}>
     */
    private function waistLengthSizes(): array
    {
        $sizes = [];

        foreach (range(24, 44) as $waist) {
            foreach (range(28, 36) as $length) {
                $sizes[] = [
                    'value' => "W{$waist}-L{$length}",
                    'en' => "W{$waist} L{$length}",
                    'ar' => "W{$waist} L{$length}",
                ];
            }
        }

        return $sizes;
    }

    /**
     * @return list<array{value: string, en: string, ar: string, conversions: array{uk: float, us_men: float, us_women: float}|null}>
     */
    private function shoeSizes(): array
    {
        $sizes = [];

        for ($eu = 16.0; $eu <= 50.0; $eu += 0.5) {
            $label = rtrim(rtrim(number_format($eu, 1, '.', ''), '0'), '.');
            $conversions = null;

            if ($eu >= 35) {
                // Approximate adult conversion, rounded to the nearest half size.
                $uk = round((0.8 * $eu - 25.3) * 2) / 2;
                $conversions = ['uk' => $uk, 'us_men' => $uk + 1, 'us_women' => $uk + 2];
            }

            $sizes[] = ['value' => $label, 'en' => 'EU '.$label, 'ar' => 'EU '.$label, 'conversions' => $conversions];
        }

        return $sizes;
    }

    /**
     * @return list<array{value: string, en: string, ar: string}>
     */
    private function kidsAgeSizes(): array
    {
        $sizes = [
            ['value' => '0-3m', 'en' => '0–3 months', 'ar' => '0–3 شهور'],
            ['value' => '3-6m', 'en' => '3–6 months', 'ar' => '3–6 شهور'],
            ['value' => '6-9m', 'en' => '6–9 months', 'ar' => '6–9 شهور'],
            ['value' => '9-12m', 'en' => '9–12 months', 'ar' => '9–12 شهرًا'],
        ];

        foreach (range(1, 13) as $year) {
            $next = $year + 1;
            $sizes[] = ['value' => "{$year}-{$next}y", 'en' => "{$year}–{$next} years", 'ar' => "{$year}–{$next} سنوات"];
        }

        return $sizes;
    }
}
