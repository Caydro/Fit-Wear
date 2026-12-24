<?php

namespace Database\Seeders;

use App\Models\LegalDocument;
use Illuminate\Database\Seeder;

/**
 * Version 1 of the terms, privacy policy and prohibited-items list, in English and Arabic.
 * Starting texts only: they must be reviewed by a lawyer before launch. A change is published
 * as a new version (never edit a published one), and members are asked to accept it again.
 */
class LegalDocumentSeeder extends Seeder
{
    /**
     * First versions of the legal texts. Drafts: a lawyer has to review them.
     */
    public function run(): void
    {
        foreach ($this->documents() as [$slug, $locale, $title, $body]) {
            LegalDocument::query()->firstOrCreate(
                ['slug' => $slug, 'locale' => $locale, 'version' => 1],
                ['title' => $title, 'body' => $body, 'published_at' => now()],
            );
        }
    }

    /**
     * @return list<array{0: string, 1: string, 2: string, 3: string}>
     */
    private function documents(): array
    {
        return [
            ['terms', 'en', 'Terms of use', <<<'TXT'
1. About FitWear
FitWear lets members exchange, sell and give away clothes and shoes. FitWear is a meeting place: the deal is between members.

2. Your account
You must be at least 18 years old, give true information and keep your account secure. A verified phone number is needed to list items, chat or make offers.

3. Listing items
List only items you own and are allowed to sell. Describe the size, material and condition honestly and use your own photos. Items on the prohibited-items list are not allowed.

4. Deals and payments
Prices, offers and exchanges are agreed between members. Payments made in the app are held until the buyer confirms receipt. Cash on meet-up is not protected by FitWear.

5. Fees
Any fee is shown before you confirm. Fees can change; the fee shown when a deal is accepted is the one that applies.

6. Safety and conduct
Meet in public places, check items before confirming, and never share passwords or codes. Harassment, scams and fake listings lead to removal of content and suspension of the account.

7. Ending your account
You can delete your account at any time from Settings. We may suspend accounts that break these terms.

8. Changes
When these terms change we will ask you to accept the new version.
TXT],
            ['terms', 'ar', 'شروط الاستخدام', <<<'TXT'
1. عن FitWear
يتيح FitWear للأعضاء تبادل الملابس والأحذية وبيعها والتبرع بها. FitWear مكان للقاء، والصفقة تتم بين الأعضاء.

2. حسابك
يجب ألا يقل عمرك عن 18 عامًا، وأن تقدم معلومات صحيحة وتحافظ على أمان حسابك. يلزم رقم هاتف موثّق لعرض القطع أو المحادثة أو تقديم العروض.

3. عرض القطع
اعرض فقط القطع التي تملكها ويحق لك بيعها. صِف المقاس والخامة والحالة بصدق واستخدم صورك الخاصة. القطع المذكورة في قائمة المحظورات غير مسموح بها.

4. الصفقات والدفع
يتفق الأعضاء فيما بينهم على الأسعار والعروض والتبادل. المبالغ المدفوعة داخل التطبيق تُحتجز حتى يؤكد المشتري الاستلام. الدفع نقدًا عند اللقاء غير مشمول بحماية FitWear.

5. الرسوم
تظهر أي رسوم قبل التأكيد. قد تتغير الرسوم، والرسوم المطبّقة هي المعروضة عند قبول الصفقة.

6. الأمان والسلوك
التقِ في أماكن عامة، وافحص القطعة قبل التأكيد، ولا تشارك كلمات المرور أو الرموز أبدًا. التحرش والاحتيال والإعلانات المزيفة تؤدي إلى حذف المحتوى وإيقاف الحساب.

7. إنهاء حسابك
يمكنك حذف حسابك في أي وقت من الإعدادات. قد نوقف الحسابات التي تخالف هذه الشروط.

8. التغييرات
عند تغيير هذه الشروط سنطلب منك الموافقة على الإصدار الجديد.
TXT],
            ['privacy', 'en', 'Privacy policy', <<<'TXT'
1. What we collect
Your name, phone number, email, profile photo, sizes, saved places, listings, messages and deal history.

2. Your location
We store the exact location of your saved places and items, but other members only ever see an approximate area (about 500 m) and the area name. Location data is removed from your photos.

3. Why we use it
To run your account, show items near you, keep deals safe, prevent fraud, and send you notifications you can turn off.

4. Who sees it
Other members see your name, photo, rating and approximate area. Your phone number is never shown to other members. Payment providers receive only what they need to process a payment.

5. Your choices
You can edit your profile, download a copy of your data and delete your account from Settings.

6. How long we keep it
Until you delete your account, except records the law requires us to keep (such as payment records).
TXT],
            ['privacy', 'ar', 'سياسة الخصوصية', <<<'TXT'
1. ما نجمعه
اسمك ورقم هاتفك وبريدك الإلكتروني وصورتك الشخصية ومقاساتك وأماكنك المحفوظة وقطعك المعروضة ورسائلك وسجل صفقاتك.

2. موقعك
نحفظ الموقع الدقيق لأماكنك وقطعك، لكن الأعضاء الآخرين لا يرون إلا منطقة تقريبية (نحو 500 متر) واسم المنطقة. تُحذف بيانات الموقع من صورك.

3. لماذا نستخدمها
لتشغيل حسابك، وعرض القطع القريبة منك، وتأمين الصفقات، ومنع الاحتيال، وإرسال إشعارات يمكنك إيقافها.

4. من يراها
يرى الأعضاء الآخرون اسمك وصورتك وتقييمك ومنطقتك التقريبية. لا يظهر رقم هاتفك لأي عضو آخر. لا يحصل مزودو الدفع إلا على ما يلزم لتنفيذ عملية الدفع.

5. اختياراتك
يمكنك تعديل ملفك الشخصي وتنزيل نسخة من بياناتك وحذف حسابك من الإعدادات.

6. مدة الاحتفاظ
حتى تحذف حسابك، باستثناء السجلات التي يلزمنا القانون بالاحتفاظ بها (مثل سجلات الدفع).
TXT],
            ['prohibited-items', 'en', 'Prohibited items', <<<'TXT'
These items may not be listed on FitWear:
- Underwear, socks and swimwear bottoms that have been worn (hygiene)
- Counterfeit or replica branded items
- Stolen goods or items you do not own
- Items with offensive or hateful prints
- Uniforms of police, army or other official bodies
- Anything that is not clothing, shoes, bags or accessories
TXT],
            ['prohibited-items', 'ar', 'القطع المحظورة', <<<'TXT'
لا يجوز عرض هذه القطع على FitWear:
- الملابس الداخلية والجوارب والملابس السفلية للسباحة المستعملة (لأسباب صحية)
- القطع المقلدة أو النسخ غير الأصلية من العلامات التجارية
- المسروقات أو القطع التي لا تملكها
- القطع ذات الطباعة المسيئة أو التي تحض على الكراهية
- الزي الرسمي للشرطة أو الجيش أو الجهات الرسمية
- أي شيء ليس ملابس أو أحذية أو شنطًا أو إكسسوارات
TXT],
        ];
    }
}
