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

  @override
  String get aboutSection => 'حول التطبيق';

  @override
  String get acceptTerms => 'أوافق على شروط الاستخدام وسياسة الخصوصية';

  @override
  String get acceptTermsRequired => 'يرجى الموافقة للمتابعة.';

  @override
  String get accountDeleted => 'تم حذف حسابك.';

  @override
  String get accountSection => 'الحساب';

  @override
  String get addPlace => 'أضف مكانًا';

  @override
  String get addressDetails => 'تفاصيل (اختياري)';

  @override
  String get addressDetailsHint => 'العمارة، الدور، علامة مميزة';

  @override
  String get allowLocation => 'السماح بالموقع';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get audienceBaby => 'رضّع';

  @override
  String get audienceBoys => 'أولاد';

  @override
  String get audienceGirls => 'بنات';

  @override
  String get audienceMen => 'رجالي';

  @override
  String get audienceUnisex => 'للجنسين';

  @override
  String get audienceWomen => 'حريمي';

  @override
  String get bioHint => 'ما الذي تحب ارتداءه وتبادله؟';

  @override
  String get bioLabel => 'نبذة عنك';

  @override
  String get cancel => 'إلغاء';

  @override
  String get changeNumber => 'تغيير الرقم';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get chooseCityInstead => 'اختر مدينتي بدلًا من ذلك';

  @override
  String get chooseCityTitle => 'اختر مدينتك';

  @override
  String get chooseFromGallery => 'اختر من المعرض';

  @override
  String get chooseLanguageBody => 'يمكنك تغيير ذلك في أي وقت من الإعدادات.';

  @override
  String get chooseLanguageTitle => 'اختر لغتك';

  @override
  String get cityLabel => 'المدينة';

  @override
  String get codeLabel => 'الرمز';

  @override
  String get completeProfileSubtitle => 'أخبر الأعضاء الآخرين بماذا ينادونك.';

  @override
  String get completeProfileTitle => 'خطوة أخيرة';

  @override
  String get confirmLocation => 'تأكيد الموقع';

  @override
  String get continueAction => 'متابعة';

  @override
  String get continueWithApple => 'المتابعة باستخدام Apple';

  @override
  String get continueWithEmail => 'المتابعة بالبريد الإلكتروني';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get continueWithPhone => 'المتابعة برقم الهاتف';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get defaultPlace => 'افتراضي';

  @override
  String get delete => 'حذف';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountAction => 'احذف حسابي';

  @override
  String get deleteAccountBody =>
      'حذف حسابك يزيل ملفك الشخصي ومقاساتك وأماكنك المحفوظة ويسجل خروجك من كل الأجهزة. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteAccountConfirm => 'أفهم أنه لا يمكن التراجع عن ذلك';

  @override
  String deletePlaceTitle(String label) {
    return 'حذف \"$label\"؟';
  }

  @override
  String documentVersion(int version) {
    return 'الإصدار $version';
  }

  @override
  String get downloadData => 'تنزيل بياناتي';

  @override
  String get edit => 'تعديل';

  @override
  String get editPlace => 'تعديل المكان';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get emailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get exportPreparing => 'جارٍ تجهيز بياناتك… اضغط للتحقق';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get findingPlace => 'جارٍ تحديد المكان…';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get forgotSubtitle => 'سنرسل إليك رمزًا من 6 أرقام بالبريد.';

  @override
  String get forgotTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get guestBody => 'سجّل الدخول لعرض القطع وتقديم العروض والمحادثة بأمان مع الأعضاء.';

  @override
  String get guestTitle => 'انضم إلى FitWear';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get legalNoteAnd => ' و';

  @override
  String get legalNotePrefix => 'بالمتابعة فإنك توافق على ';

  @override
  String get locationDenied => 'الوصول إلى الموقع متوقف. يمكنك تحريك الخريطة بنفسك.';

  @override
  String get locationExplainBody =>
      'نستخدم موقعك لعرض الملابس القريبة منك وترتيبها حسب المسافة. لا يرى الأعضاء الآخرون موقعك الدقيق أبدًا.';

  @override
  String get locationExplainTitle => 'اعثر على ملابس قريبة منك';

  @override
  String get locationLabel => 'الموقع';

  @override
  String get locationServiceOff => 'خدمة الموقع متوقفة على هذا الهاتف.';

  @override
  String get makeDefault => 'اجعله الافتراضي';

  @override
  String get moreActions => 'إجراءات أخرى';

  @override
  String get moreSection => 'المزيد';

  @override
  String get mySizes => 'مقاساتي';

  @override
  String get mySizesHelp => 'اختر المقاسات التي ترتديها. ستظهر أولًا في الصفحة الرئيسية والفلاتر.';

  @override
  String get mySizesSubtitle => 'لعرض القطع التي تناسبك';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get nameTooShort => 'أدخل حرفين على الأقل.';

  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get next => 'التالي';

  @override
  String get noCitiesFound => 'لا توجد مدن مطابقة لبحثك.';

  @override
  String get noPlacesBody => 'احفظ المنزل أو العمل لعرض القطع واللقاء بشكل أسرع.';

  @override
  String get noPlacesFound => 'لم يتم العثور على أماكن.';

  @override
  String get noPlacesTitle => 'لا توجد أماكن محفوظة بعد';

  @override
  String get notAdded => 'غير مضاف';

  @override
  String get onboardingExchangeBody => 'بدّلها بشيء تحبه، أو بِعها، أو تبرّع بها.';

  @override
  String get onboardingExchangeTitle => 'بدّل أو بِع أو تبرّع';

  @override
  String get onboardingListBody =>
      'الملابس والأحذية التي لم تعد تناسبك يمكن أن تجد بيتًا جديدًا في دقائق.';

  @override
  String get onboardingListTitle => 'امنح ملابسك حياة ثانية';

  @override
  String get onboardingSafeBody => 'أعضاء موثّقون وتقييمات ودفع آمن داخل التطبيق.';

  @override
  String get onboardingSafeTitle => 'تعامل بأمان';

  @override
  String get openSettings => 'افتح الإعدادات';

  @override
  String get openSourceLicences => 'تراخيص المصادر المفتوحة';

  @override
  String get otpFieldLabel => 'رمز من 6 أرقام';

  @override
  String otpSubtitle(String phone) {
    return 'أدخل الرمز الذي أرسلناه إلى $phone';
  }

  @override
  String get otpTitle => 'أدخل الرمز';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordRules => '8 أحرف على الأقل تتضمن حروفًا وأرقامًا.';

  @override
  String get phoneHint => '01X XXXX XXXX';

  @override
  String get phoneInvalid => 'أدخل رقم موبايل صحيحًا.';

  @override
  String get phoneLabel => 'رقم الهاتف';

  @override
  String get phoneSmsNote =>
      'سنرسل إليك رمزًا لمرة واحدة برسالة نصية. قد تُطبق رسوم الرسائل المعتادة.';

  @override
  String get phoneSubtitle => 'سنرسل إليك رمزًا لتسجيل الدخول أو إنشاء حسابك.';

  @override
  String get phoneTitle => 'رقم هاتفك';

  @override
  String get phoneVerifiedBadge => 'هاتف موثّق';

  @override
  String get phoneVerifiedMessage => 'تم التحقق من رقم هاتفك.';

  @override
  String get pickLocationTitle => 'اختر الموقع';

  @override
  String get pickOnMap => 'حدّد على الخريطة';

  @override
  String get pickOnMapRequired => 'اختر الموقع على الخريطة.';

  @override
  String get placeHome => 'المنزل';

  @override
  String get placeName => 'الاسم';

  @override
  String get placePrivacyNote =>
      'أنت فقط ترى هذه النقطة الدقيقة. يرى الأعضاء الآخرون اسم المنطقة فقط.';

  @override
  String get placeWork => 'العمل';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get profileSaved => 'تم حفظ الملف الشخصي.';

  @override
  String get prohibitedItems => 'القطع المحظورة';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get requestDataCopy => 'احصل على نسخة من بياناتي';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String resendIn(int seconds) {
    return 'إعادة الإرسال خلال $seconds ث';
  }

  @override
  String get resetPassword => 'تعيين كلمة المرور الجديدة';

  @override
  String resetSubtitle(String email) {
    return 'أدخل الرمز المرسل إلى $email واختر كلمة مرور جديدة.';
  }

  @override
  String get resetTitle => 'تحقق من بريدك';

  @override
  String get save => 'حفظ';

  @override
  String get savedPlaces => 'الأماكن المحفوظة';

  @override
  String get searchCities => 'ابحث عن مدينة';

  @override
  String get searchPlaces => 'ابحث عن مكان';

  @override
  String get selectedPoint => 'النقطة المحددة';

  @override
  String get sendCode => 'أرسل الرمز';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signInOrJoin => 'سجّل الدخول أو أنشئ حسابًا';

  @override
  String get signInSubtitle => 'بدّل وبِع الملابس مع أشخاص قريبين منك.';

  @override
  String get signInTitle => 'أهلًا بك في FitWear';

  @override
  String get signInWithEmail => 'تسجيل الدخول بالبريد';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutConfirmTitle => 'تسجيل الخروج من FitWear؟';

  @override
  String get sizesSaved => 'تم حفظ مقاساتك.';

  @override
  String get skip => 'تخطي';

  @override
  String get takePhoto => 'التقط صورة';

  @override
  String get termsOfUse => 'شروط الاستخدام';

  @override
  String get unnamedMember => 'عضو FitWear';

  @override
  String get useAnotherEmail => 'استخدم بريدًا آخر';

  @override
  String get useMyLocation => 'استخدم موقعي';

  @override
  String get verifyPhoneAction => 'توثيق الهاتف';

  @override
  String get verifyPhoneCalloutBody => 'يلزم هاتف موثّق لعرض القطع والمحادثة وتقديم العروض.';

  @override
  String get verifyPhoneCalloutTitle => 'وثّق رقم هاتفك';

  @override
  String get verifyPhoneSubtitle => 'سنرسل رمزًا لتأكيد أن هذا الرقم يخصك.';

  @override
  String get verifyPhoneTitle => 'وثّق رقم هاتفك';

  @override
  String get yourData => 'بياناتك';
}
