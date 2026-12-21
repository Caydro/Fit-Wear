// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'FitWear';

  @override
  String get appTagline => 'تبادل الملابس';

  @override
  String get wordmarkFit => 'Fit';

  @override
  String get wordmarkWear => 'Wear';

  @override
  String get loadingLabel => 'جارٍ التحميل';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get close => 'إغلاق';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSearch => 'البحث';

  @override
  String get navSell => 'أضف قطعة';

  @override
  String get navDeals => 'الصفقات';

  @override
  String get navProfile => 'حسابي';

  @override
  String upcomingSectionTitle(String section) {
    return 'قسم $section قادم قريبًا';
  }

  @override
  String get upcomingSectionBody => 'هذا الجزء من FitWear سيتوفر في تحديث قادم.';

  @override
  String get errorNetwork => 'لا يوجد اتصال بالإنترنت. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get errorTimeout => 'الاتصال بطيء. يرجى المحاولة مرة أخرى.';

  @override
  String get errorServer => 'حدث خطأ من جانبنا. يرجى المحاولة لاحقًا.';

  @override
  String get errorUnauthorized => 'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorForbidden => 'غير مسموح لك بالقيام بهذا الإجراء.';

  @override
  String get errorNotFound => 'لم نتمكن من العثور على ما تبحث عنه.';

  @override
  String get errorConflict => 'تم تعديل هذا من قبل شخص آخر. حدّث الصفحة وحاول مرة أخرى.';

  @override
  String get errorValidation => 'يرجى مراجعة الحقول المحددة.';

  @override
  String errorRateLimited(int seconds) {
    return 'محاولات كثيرة. يرجى الانتظار $seconds ثانية.';
  }

  @override
  String get errorRateLimitedShort => 'محاولات كثيرة. يرجى الانتظار قليلًا.';

  @override
  String get errorServiceUnavailable => 'FitWear غير متاح مؤقتًا. سنعود قريبًا.';

  @override
  String get errorCache => 'تعذّرت قراءة البيانات المحفوظة.';

  @override
  String get errorUnknown => 'حدث شيء غير متوقع. يرجى المحاولة مرة أخرى.';

  @override
  String get offlineBanner => 'أنت غير متصل. قد لا يكون بعض المحتوى محدّثًا.';

  @override
  String get startupFailedTitle => 'تعذّر تشغيل FitWear';

  @override
  String get forceUpdateTitle => 'يلزم التحديث';

  @override
  String get forceUpdateBody =>
      'هذا الإصدار من FitWear لم يعد مدعومًا. يرجى التحديث لمواصلة التبادل والبيع بأمان.';

  @override
  String get forceUpdateAction => 'حدّث الآن';

  @override
  String get maintenanceTitle => 'نعمل على تحسين FitWear';

  @override
  String get maintenanceBody => 'التطبيق قيد الصيانة. يرجى العودة قريبًا.';

  @override
  String get designGalleryTitle => 'نظام التصميم';

  @override
  String get designGalleryOpen => 'افتح نظام التصميم';

  @override
  String get galleryColors => 'الألوان';

  @override
  String get galleryTypography => 'الخطوط';

  @override
  String get galleryButtons => 'الأزرار';

  @override
  String get galleryLoaders => 'مؤشرات التحميل';

  @override
  String get galleryStates => 'حالات الشاشة';

  @override
  String get galleryPrimaryButton => 'قدّم عرضًا';

  @override
  String get gallerySecondaryButton => 'اقترح تبادلًا';

  @override
  String get galleryTextButton => 'عرض التفاصيل';

  @override
  String get galleryEmptyTitle => 'لا توجد قطع قريبة بعد';

  @override
  String get galleryEmptyBody => 'وسّع المسافة لترى ملابس أكثر حولك.';

  @override
  String get galleryEmptyAction => 'وسّع المسافة';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';
}
