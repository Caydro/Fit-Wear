<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Color;
use App\Models\Material;
use App\Models\SizeSystem;
use App\Models\Tag;
use Illuminate\Database\Seeder;

/**
 * Categories, materials, colours and tags. Safe to re-run: rows are matched by slug.
 * Underwear and socks are deliberately absent (not allowed for hygiene reasons).
 */
class CatalogSeeder extends Seeder
{
    private const ALL = ['men', 'women', 'unisex', 'boys', 'girls', 'baby'];

    private const ADULTS_AND_KIDS = ['men', 'women', 'unisex', 'boys', 'girls'];

    private const WOMEN_GIRLS = ['women', 'girls'];

    private const CLOTHES = ['letter', 'eu_numeric', 'kids_age'];

    private const TROUSERS = ['waist_length', 'letter', 'eu_numeric', 'kids_age'];

    private const SHOES = ['shoe_eu'];

    private const ONE_SIZE = ['letter'];

    /**
     * Categories, materials, colours and tags. Safe to run again.
     */
    public function run(): void
    {
        $this->seedCategories();
        $this->seedMaterials();
        $this->seedColors();
        $this->seedTags();
    }

    private function seedCategories(): void
    {
        $sizeSystemIds = SizeSystem::query()->pluck('id', 'code');

        foreach ($this->categories() as $parentSort => $parent) {
            $children = $parent['children'];
            $parentAudiences = array_values(array_unique(array_merge(...array_column($children, 3))));

            $parentModel = Category::query()->updateOrCreate(['slug' => $parent['slug']], [
                'parent_id' => null,
                'name_en' => $parent['en'],
                'name_ar' => $parent['ar'],
                'audiences' => $parentAudiences,
                'is_active' => true,
                'sort' => $parentSort,
            ]);

            foreach ($children as $childSort => [$slug, $en, $ar, $audiences, $systems]) {
                $child = Category::query()->updateOrCreate(['slug' => $slug], [
                    'parent_id' => $parentModel->id,
                    'name_en' => $en,
                    'name_ar' => $ar,
                    'audiences' => $audiences,
                    'is_active' => true,
                    'sort' => $childSort,
                ]);

                $child->sizeSystems()->sync(collect($systems)->map(fn (string $code): int => $sizeSystemIds[$code])->all());
            }
        }
    }

    /**
     * @return list<array{slug: string, en: string, ar: string, children: list<array{0: string, 1: string, 2: string, 3: list<string>, 4: list<string>}>}>
     */
    private function categories(): array
    {
        return [
            ['slug' => 'tops', 'en' => 'Tops', 'ar' => 'ملابس علوية', 'children' => [
                ['t-shirts', 'T-shirts', 'تيشيرتات', self::ALL, self::CLOTHES],
                ['shirts', 'Shirts', 'قمصان', self::ALL, self::CLOTHES],
                ['blouses', 'Blouses', 'بلوزات', self::WOMEN_GIRLS, self::CLOTHES],
                ['polo-shirts', 'Polo shirts', 'قمصان بولو', self::ADULTS_AND_KIDS, self::CLOTHES],
                ['tank-tops', 'Tank tops', 'توبات بدون أكمام', self::ADULTS_AND_KIDS, self::CLOTHES],
                ['crop-tops', 'Crop tops', 'كروب توب', self::WOMEN_GIRLS, self::CLOTHES],
            ]],
            ['slug' => 'sweatshirts-hoodies', 'en' => 'Sweatshirts and hoodies', 'ar' => 'سويت شيرت وهوديز', 'children' => [
                ['sweatshirts', 'Sweatshirts', 'سويت شيرت', self::ALL, self::CLOTHES],
                ['hoodies', 'Hoodies', 'هوديز', self::ALL, self::CLOTHES],
                ['zip-hoodies', 'Zip hoodies', 'هوديز بسحّاب', self::ALL, self::CLOTHES],
            ]],
            ['slug' => 'knitwear', 'en' => 'Knitwear', 'ar' => 'تريكو', 'children' => [
                ['sweaters', 'Sweaters', 'بلوفرات', self::ALL, self::CLOTHES],
                ['cardigans', 'Cardigans', 'كارديجان', self::ALL, self::CLOTHES],
                ['knit-vests', 'Vests', 'فيست تريكو', self::ADULTS_AND_KIDS, self::CLOTHES],
            ]],
            ['slug' => 'jackets-coats', 'en' => 'Jackets and coats', 'ar' => 'جواكت ومعاطف', 'children' => [
                ['jackets', 'Jackets', 'جواكت', self::ALL, self::CLOTHES],
                ['denim-jackets', 'Denim jackets', 'جواكت جينز', self::ADULTS_AND_KIDS, self::CLOTHES],
                ['leather-jackets', 'Leather jackets', 'جواكت جلد', self::ADULTS_AND_KIDS, self::CLOTHES],
                ['puffer-jackets', 'Puffer jackets', 'جواكت منفوخة', self::ALL, self::CLOTHES],
                ['coats', 'Coats', 'معاطف', self::ALL, self::CLOTHES],
                ['trench-coats', 'Trench coats', 'ترنش كوت', ['men', 'women', 'unisex'], self::CLOTHES],
                ['blazers', 'Blazers', 'بليزر', self::ADULTS_AND_KIDS, self::CLOTHES],
            ]],
            ['slug' => 'bottoms', 'en' => 'Bottoms', 'ar' => 'ملابس سفلية', 'children' => [
                ['jeans', 'Jeans', 'جينز', self::ALL, self::TROUSERS],
                ['trousers', 'Trousers', 'بناطيل', self::ALL, self::TROUSERS],
                ['chinos', 'Chinos', 'تشينو', self::ADULTS_AND_KIDS, self::TROUSERS],
                ['joggers', 'Joggers', 'جوجر', self::ALL, self::CLOTHES],
                ['shorts', 'Shorts', 'شورتات', self::ALL, self::CLOTHES],
                ['skirts', 'Skirts', 'جيبات', self::WOMEN_GIRLS, self::CLOTHES],
                ['leggings', 'Leggings', 'ليجن', ['women', 'girls', 'baby'], self::CLOTHES],
            ]],
            ['slug' => 'dresses-sets', 'en' => 'Dresses and sets', 'ar' => 'فساتين وأطقم', 'children' => [
                ['dresses', 'Dresses', 'فساتين', ['women', 'girls', 'baby'], self::CLOTHES],
                ['jumpsuits', 'Jumpsuits', 'جمبسوت', ['women', 'girls', 'baby'], self::CLOTHES],
                ['matching-sets', 'Matching sets', 'أطقم متناسقة', self::ALL, self::CLOTHES],
                ['abayas', 'Abayas', 'عبايات', self::WOMEN_GIRLS, self::CLOTHES],
                ['modest-wear', 'Modest wear', 'ملابس محتشمة', self::WOMEN_GIRLS, self::CLOTHES],
            ]],
            ['slug' => 'suits-formal', 'en' => 'Suits and formal wear', 'ar' => 'بدل وملابس رسمية', 'children' => [
                ['suits', 'Suits', 'بدل', ['men', 'women', 'boys'], self::CLOTHES],
                ['formal-wear', 'Other formal wear', 'ملابس رسمية أخرى', self::ADULTS_AND_KIDS, self::CLOTHES],
            ]],
            ['slug' => 'sportswear', 'en' => 'Sportswear', 'ar' => 'ملابس رياضية', 'children' => [
                ['sport-tops', 'Sport tops', 'توبات رياضية', self::ADULTS_AND_KIDS, self::CLOTHES],
                ['sport-bottoms', 'Sport bottoms', 'بناطيل وشورتات رياضية', self::ADULTS_AND_KIDS, self::CLOTHES],
                ['tracksuits', 'Tracksuits', 'ترينجات', self::ALL, self::CLOTHES],
                ['swimwear', 'Swimwear', 'ملابس سباحة', self::ALL, self::CLOTHES],
            ]],
            ['slug' => 'shoes', 'en' => 'Shoes', 'ar' => 'أحذية', 'children' => [
                ['sneakers', 'Sneakers', 'سنيكرز', self::ADULTS_AND_KIDS, self::SHOES],
                ['running-shoes', 'Running shoes', 'أحذية جري', self::ADULTS_AND_KIDS, self::SHOES],
                ['boots', 'Boots', 'بوت', self::ADULTS_AND_KIDS, self::SHOES],
                ['ankle-boots', 'Ankle boots', 'هاف بوت', ['men', 'women', 'unisex'], self::SHOES],
                ['formal-shoes', 'Formal shoes', 'أحذية رسمية', ['men', 'women', 'boys'], self::SHOES],
                ['loafers', 'Loafers', 'لوفر', ['men', 'women', 'unisex'], self::SHOES],
                ['heels', 'Heels', 'كعب عالي', ['women'], self::SHOES],
                ['flats', 'Flats', 'فلات', self::WOMEN_GIRLS, self::SHOES],
                ['sandals', 'Sandals', 'صنادل', self::ALL, self::SHOES],
                ['slippers', 'Slippers', 'شباشب', self::ALL, self::SHOES],
                ['kids-shoes', 'Kids\' shoes', 'أحذية أطفال', ['boys', 'girls', 'baby'], self::SHOES],
            ]],
            ['slug' => 'bags', 'en' => 'Bags', 'ar' => 'شنط', 'children' => [
                ['handbags', 'Handbags', 'شنط يد', ['women', 'unisex'], self::ONE_SIZE],
                ['backpacks', 'Backpacks', 'شنط ظهر', self::ADULTS_AND_KIDS, self::ONE_SIZE],
                ['crossbody-bags', 'Crossbody bags', 'شنط كروس', ['men', 'women', 'unisex'], self::ONE_SIZE],
                ['wallets', 'Wallets', 'محافظ', ['men', 'women', 'unisex'], self::ONE_SIZE],
            ]],
            ['slug' => 'accessories', 'en' => 'Accessories', 'ar' => 'إكسسوارات', 'children' => [
                ['belts', 'Belts', 'أحزمة', self::ADULTS_AND_KIDS, self::ONE_SIZE],
                ['hats', 'Hats', 'قبعات', self::ALL, self::ONE_SIZE],
                ['scarves', 'Scarves', 'أوشحة', self::ADULTS_AND_KIDS, self::ONE_SIZE],
                ['sunglasses', 'Sunglasses', 'نظارات شمس', self::ADULTS_AND_KIDS, self::ONE_SIZE],
            ]],
        ];
    }

    private function seedMaterials(): void
    {
        $materials = [
            ['cotton', 'Cotton', 'قطن'],
            ['polyester', 'Polyester', 'بوليستر'],
            ['wool', 'Wool', 'صوف'],
            ['linen', 'Linen', 'كتان'],
            ['silk', 'Silk', 'حرير'],
            ['denim', 'Denim', 'دنيم'],
            ['leather', 'Leather', 'جلد طبيعي'],
            ['faux-leather', 'Faux leather', 'جلد صناعي'],
            ['suede', 'Suede', 'شامواه'],
            ['nylon', 'Nylon', 'نايلون'],
            ['viscose-rayon', 'Viscose/Rayon', 'فيسكوز/رايون'],
            ['cashmere', 'Cashmere', 'كشمير'],
            ['fleece', 'Fleece', 'فليس'],
            ['spandex-elastane', 'Spandex/Elastane', 'سباندكس/إيلاستين'],
            ['blend', 'Blend', 'خامات مختلطة'],
            ['other', 'Other', 'أخرى'],
        ];

        foreach ($materials as $sort => [$slug, $en, $ar]) {
            Material::query()->updateOrCreate(['slug' => $slug], ['name_en' => $en, 'name_ar' => $ar, 'sort' => $sort, 'is_active' => true]);
        }
    }

    private function seedColors(): void
    {
        // "multicolor" has no single hex; the app draws it as a gradient swatch.
        $colors = [
            ['black', 'Black', 'أسود', '#000000'],
            ['white', 'White', 'أبيض', '#FFFFFF'],
            ['grey', 'Grey', 'رمادي', '#9E9E9E'],
            ['beige', 'Beige', 'بيج', '#D8C3A5'],
            ['brown', 'Brown', 'بني', '#795548'],
            ['navy', 'Navy', 'كحلي', '#1F2A44'],
            ['blue', 'Blue', 'أزرق', '#1E88E5'],
            ['light-blue', 'Light blue', 'لبني', '#90CAF9'],
            ['green', 'Green', 'أخضر', '#43A047'],
            ['olive', 'Olive', 'زيتي', '#6B7A3A'],
            ['red', 'Red', 'أحمر', '#E53935'],
            ['burgundy', 'Burgundy', 'نبيتي', '#7B1E3A'],
            ['pink', 'Pink', 'وردي', '#F48FB1'],
            ['purple', 'Purple', 'بنفسجي', '#8E24AA'],
            ['yellow', 'Yellow', 'أصفر', '#FDD835'],
            ['orange', 'Orange', 'برتقالي', '#FB8C00'],
            ['gold', 'Gold', 'ذهبي', '#C9A227'],
            ['silver', 'Silver', 'فضي', '#BDBDBD'],
            ['multicolor', 'Multicolour', 'متعدد الألوان', '#FFFFFF'],
        ];

        foreach ($colors as $sort => [$slug, $en, $ar, $hex]) {
            Color::query()->updateOrCreate(['slug' => $slug], ['name_en' => $en, 'name_ar' => $ar, 'hex' => $hex, 'sort' => $sort, 'is_active' => true]);
        }
    }

    private function seedTags(): void
    {
        $tags = [
            ['summer', 'season', 'Summer', 'صيفي'],
            ['winter', 'season', 'Winter', 'شتوي'],
            ['all-season', 'season', 'All seasons', 'كل المواسم'],
            ['casual', 'style', 'Casual', 'كاجوال'],
            ['formal', 'style', 'Formal', 'رسمي'],
            ['sport', 'style', 'Sport', 'رياضي'],
            ['modest', 'style', 'Modest wear', 'محتشم'],
            ['party', 'style', 'Party', 'سهرة'],
            ['vintage', 'style', 'Vintage', 'فينتاج'],
        ];

        foreach ($tags as $sort => [$slug, $group, $en, $ar]) {
            Tag::query()->updateOrCreate(['slug' => $slug], ['group' => $group, 'name_en' => $en, 'name_ar' => $ar, 'sort' => $sort, 'is_active' => true]);
        }
    }
}
