<?php

namespace Database\Seeders;

use App\Enums\FeeKey;
use App\Models\AppSetting;
use App\Models\Brand;
use App\Models\City;
use App\Models\FeeSetting;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

/**
 * Cities, brands, starting fees and app settings. Safe to re-run.
 *
 * Fees are starting defaults only. They are edited in the admin panel (milestone 8) and must be
 * confirmed by an accountant before launch.
 */
class ReferenceDataSeeder extends Seeder
{
    /**
     * Cities, brands, fees and app settings. Safe to run again.
     */
    public function run(): void
    {
        $this->seedCities();
        $this->seedBrands();
        $this->seedFees();
        $this->seedAppSettings();
    }

    private function seedCities(): void
    {
        // [slug, name_en, name_ar, governorate_en, governorate_ar, lat, lng]: city centres, approximate.
        $cities = [
            ['cairo', 'Cairo', 'القاهرة', 'Cairo', 'القاهرة', 30.0444, 31.2357],
            ['new-cairo', 'New Cairo', 'القاهرة الجديدة', 'Cairo', 'القاهرة', 30.0074, 31.4913],
            ['giza', 'Giza', 'الجيزة', 'Giza', 'الجيزة', 30.0131, 31.2089],
            ['6th-of-october', '6th of October', 'السادس من أكتوبر', 'Giza', 'الجيزة', 29.9285, 30.9188],
            ['alexandria', 'Alexandria', 'الإسكندرية', 'Alexandria', 'الإسكندرية', 31.2001, 29.9187],
            ['shubra-el-kheima', 'Shubra El Kheima', 'شبرا الخيمة', 'Qalyubia', 'القليوبية', 30.1286, 31.2422],
            ['banha', 'Banha', 'بنها', 'Qalyubia', 'القليوبية', 30.4660, 31.1858],
            ['obour', 'Obour', 'العبور', 'Qalyubia', 'القليوبية', 30.2283, 31.4790],
            ['port-said', 'Port Said', 'بورسعيد', 'Port Said', 'بورسعيد', 31.2653, 32.3019],
            ['suez', 'Suez', 'السويس', 'Suez', 'السويس', 29.9668, 32.5498],
            ['ismailia', 'Ismailia', 'الإسماعيلية', 'Ismailia', 'الإسماعيلية', 30.5965, 32.2715],
            ['mansoura', 'Mansoura', 'المنصورة', 'Dakahlia', 'الدقهلية', 31.0409, 31.3785],
            ['damietta', 'Damietta', 'دمياط', 'Damietta', 'دمياط', 31.4175, 31.8144],
            ['tanta', 'Tanta', 'طنطا', 'Gharbia', 'الغربية', 30.7865, 31.0004],
            ['el-mahalla-el-kubra', 'El Mahalla El Kubra', 'المحلة الكبرى', 'Gharbia', 'الغربية', 30.9697, 31.1669],
            ['zagazig', 'Zagazig', 'الزقازيق', 'Sharqia', 'الشرقية', 30.5877, 31.5020],
            ['10th-of-ramadan', '10th of Ramadan', 'العاشر من رمضان', 'Sharqia', 'الشرقية', 30.2963, 31.7452],
            ['shibin-el-kom', 'Shibin El Kom', 'شبين الكوم', 'Monufia', 'المنوفية', 30.5527, 31.0094],
            ['kafr-el-sheikh', 'Kafr El Sheikh', 'كفر الشيخ', 'Kafr El Sheikh', 'كفر الشيخ', 31.1107, 30.9388],
            ['damanhur', 'Damanhur', 'دمنهور', 'Beheira', 'البحيرة', 31.0341, 30.4682],
            ['faiyum', 'Faiyum', 'الفيوم', 'Faiyum', 'الفيوم', 29.3084, 30.8428],
            ['beni-suef', 'Beni Suef', 'بني سويف', 'Beni Suef', 'بني سويف', 29.0661, 31.0994],
            ['minya', 'Minya', 'المنيا', 'Minya', 'المنيا', 28.0871, 30.7618],
            ['asyut', 'Asyut', 'أسيوط', 'Asyut', 'أسيوط', 27.1783, 31.1859],
            ['sohag', 'Sohag', 'سوهاج', 'Sohag', 'سوهاج', 26.5591, 31.6957],
            ['qena', 'Qena', 'قنا', 'Qena', 'قنا', 26.1551, 32.7160],
            ['luxor', 'Luxor', 'الأقصر', 'Luxor', 'الأقصر', 25.6872, 32.6396],
            ['aswan', 'Aswan', 'أسوان', 'Aswan', 'أسوان', 24.0889, 32.8998],
            ['hurghada', 'Hurghada', 'الغردقة', 'Red Sea', 'البحر الأحمر', 27.2579, 33.8116],
            ['sharm-el-sheikh', 'Sharm El Sheikh', 'شرم الشيخ', 'South Sinai', 'جنوب سيناء', 27.9158, 34.3299],
            ['arish', 'Arish', 'العريش', 'North Sinai', 'شمال سيناء', 31.1316, 33.7984],
            ['marsa-matruh', 'Marsa Matruh', 'مرسى مطروح', 'Matrouh', 'مطروح', 31.3543, 27.2373],
            ['kharga', 'Kharga', 'الخارجة', 'New Valley', 'الوادي الجديد', 25.4390, 30.5586],
        ];

        foreach ($cities as $sort => [$slug, $en, $ar, $govEn, $govAr, $lat, $lng]) {
            City::query()->updateOrCreate(['slug' => $slug], [
                'name_en' => $en,
                'name_ar' => $ar,
                'governorate_en' => $govEn,
                'governorate_ar' => $govAr,
                'latitude' => $lat,
                'longitude' => $lng,
                'is_active' => true,
                'sort' => $sort,
            ]);
        }
    }

    private function seedBrands(): void
    {
        // International brands only. Local brands are added and flagged by admins (and by shop accounts later).
        $brands = [
            'Adidas', 'Nike', 'Puma', 'Reebok', 'New Balance', 'Skechers', 'Converse', 'Vans', 'Under Armour',
            'Zara', 'H&M', 'Mango', 'Bershka', 'Pull&Bear', 'Stradivarius', 'Massimo Dutti', 'Uniqlo',
            'LC Waikiki', 'DeFacto', 'Koton', 'Levi\'s', 'Tommy Hilfiger', 'Calvin Klein', 'Lacoste',
            'Ralph Lauren', 'Gap', 'Columbia', 'The North Face', 'American Eagle', 'Guess', 'Next',
            'Marks & Spencer', 'Clarks', 'Timberland', 'Dr. Martens', 'Crocs', 'Birkenstock', 'Aldo',
            'Charles & Keith', 'Michael Kors',
        ];

        foreach ($brands as $name) {
            Brand::query()->updateOrCreate(['slug' => Str::slug(str_replace('&', ' and ', $name))], [
                'name' => $name,
                'is_local' => false,
                'is_approved' => true,
            ]);
        }
    }

    private function seedFees(): void
    {
        $defaults = [
            FeeKey::CommissionRateBps->value => 1000,
            FeeKey::CommissionMinimumMinor->value => 1000,
            FeeKey::ProtectionRateBps->value => 500,
            FeeKey::ProtectionFixedMinor->value => 500,
            FeeKey::VatRateBps->value => 1400,
            FeeKey::PayoutMinimumMinor->value => 10000,
            FeeKey::PayoutFeeMinor->value => 0,
        ];

        foreach ($defaults as $key => $value) {
            if (! FeeSetting::query()->where('key', $key)->exists()) {
                FeeSetting::query()->create(['key' => $key, 'value' => $value, 'effective_from' => now()]);
            }
        }
    }

    private function seedAppSettings(): void
    {
        $settings = [
            'app.minimum_version' => ['android' => '1.0.0', 'ios' => '1.0.0'],
            'app.latest_version' => ['android' => '1.0.0', 'ios' => '1.0.0'],
            'app.store_urls' => [
                'android' => 'https://play.google.com/store/apps/details?id=app.fitwear',
                // Set once the App Store listing exists.
                'ios' => null,
            ],
            'app.maintenance' => false,
            'feature_flags' => [
                'give_away' => true,
                'cash_on_meetup' => true,
                'local_brands' => true,
                'item_video' => false,
            ],
        ];

        foreach ($settings as $key => $value) {
            AppSetting::query()->firstOrCreate(['key' => $key], ['value' => $value]);
        }
    }
}
