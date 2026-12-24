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

  @override
  String get addItemTitle => 'أضف قطعة';

  @override
  String get addPhotos => 'أضف صورًا';

  @override
  String get allowCashMeetup => 'أقبل الدفع نقدًا عند اللقاء';

  @override
  String get allowCashMeetupHelp => 'المدفوعات النقدية غير مشمولة بحماية FitWear.';

  @override
  String get approximateArea => 'منطقة تقريبية. يُشارك المكان الدقيق فقط بعد الاتفاق على الصفقة.';

  @override
  String get askForIt => 'اطلبها';

  @override
  String get audienceTitle => 'لمن هذه القطعة؟';

  @override
  String get back => 'رجوع';

  @override
  String get brandHint => 'ابحث عن العلامة التجارية (اختياري)';

  @override
  String get brandSelected => 'تم اختيار العلامة من القائمة.';

  @override
  String get brandTitle => 'العلامة التجارية';

  @override
  String get buyNow => 'اشترِ';

  @override
  String get categoryTitle => 'الفئة';

  @override
  String get centimetres => 'سم';

  @override
  String get changesSaved => 'تم حفظ التغييرات.';

  @override
  String get chooseCategory => 'اختر الفئة والنوع';

  @override
  String get chooseCategoryFirst => 'اختر الفئة أولًا، ثم المقاس.';

  @override
  String chooseUpTo(int count) {
    return 'اختر حتى $count';
  }

  @override
  String get clear => 'مسح';

  @override
  String get clothes => 'ملابس';

  @override
  String cmValue(String value) {
    return '$value سم';
  }

  @override
  String get colourTitle => 'اللون';

  @override
  String get completedDeals => 'صفقات مكتملة';

  @override
  String get conditionFair => 'مقبولة';

  @override
  String get conditionFairHelp => 'آثار استخدام واضحة أو عيوب بسيطة موضحة في الصور.';

  @override
  String get conditionGood => 'جيدة';

  @override
  String get conditionGoodHelp => 'مستعملة مع آثار استخدام خفيفة. بدون ثقوب أو بقع.';

  @override
  String get conditionLikeNew => 'كالجديدة';

  @override
  String get conditionLikeNewHelp => 'ارتُديت مرة أو مرتين بدون أي آثار.';

  @override
  String get conditionNewWithTags => 'جديدة بالتيكت';

  @override
  String get conditionNewWithTagsHelp => 'لم تُرتدَ أبدًا والتيكت الأصلي موجود.';

  @override
  String get conditionNewWithoutTags => 'جديدة بدون تيكت';

  @override
  String get conditionNewWithoutTagsHelp => 'لم تُرتدَ أبدًا وتمت إزالة التيكت.';

  @override
  String get conditionTitle => 'الحالة';

  @override
  String get continueEditing => 'أكمل التعديل';

  @override
  String get coverPhoto => 'الغلاف';

  @override
  String get dealExchange => 'تبادل';

  @override
  String get dealExchangeHelp => 'بدّلها بشيء تريده.';

  @override
  String get dealExchangeOrSell => 'تبادل أو بيع';

  @override
  String get dealExchangeOrSellHelp => 'منفتح على الاثنين: حدد سعرًا واقبل التبادل.';

  @override
  String get dealGiveAway => 'تبرّع';

  @override
  String get dealGiveAwayHelp => 'مجانًا لشخص سيرتديها.';

  @override
  String get dealSell => 'بيع';

  @override
  String get dealSellHelp => 'سعر محدد، ويمكن أن يكون قابلًا للتفاوض.';

  @override
  String get dealTitle => 'الصفقة';

  @override
  String get dealsComingBody =>
      'العروض والتبادل والدفع داخل التطبيق تتوفر في التحديث القادم. يمكنك الآن حفظ القطع التي تعجبك ومشاركتها.';

  @override
  String get dealsComingTitle => 'الصفقات قادمة قريبًا';

  @override
  String get deleteListingBody => 'سيُحذف الإعلان وصوره. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteListingTitle => 'حذف هذا الإعلان؟';

  @override
  String get deliveryMeetup => 'لقاء شخصي';

  @override
  String get deliveryMeetupHelp => 'التقِ في مكان عام قريب.';

  @override
  String get deliveryShipping => 'شحن';

  @override
  String get deliveryTitle => 'كيف يتم التسليم؟';

  @override
  String get discard => 'تجاهل';

  @override
  String get discardDraft => 'تجاهل المسودة';

  @override
  String get discardDraftBody => 'ستُحذف المسودة وصورها.';

  @override
  String get discardDraftTitle => 'تجاهل هذه المسودة؟';

  @override
  String get draftBanner => 'هذه مسودة. أنت فقط من يراها.';

  @override
  String get editItem => 'تعديل القطعة';

  @override
  String get euSize => 'أوروبي';

  @override
  String feeBreakdown(String fee, String vat) {
    return 'رسوم FitWear $fee + ضريبة $vat، تُدفع فقط عند البيع.';
  }

  @override
  String get finishBeforePublishing => 'أكمل الأقسام المحددة للنشر.';

  @override
  String get hiddenBanner => 'أخفى فريقنا هذا الإعلان. راجع إشعاراتك.';

  @override
  String get itemDescriptionHint => 'المقاس الفعلي، العيوب، لماذا تتخلى عنها…';

  @override
  String get itemDescriptionLabel => 'الوصف (اختياري)';

  @override
  String get itemLocationPrivacy => 'يرى الآخرون اسم المنطقة ونقطة تقريبية فقط.';

  @override
  String get itemLocationTitle => 'أين القطعة؟';

  @override
  String get itemPublished => 'قطعتك معروضة الآن.';

  @override
  String get itemTitleHint => 'مثال: جاكيت جينز أزرق';

  @override
  String get itemTitleLabel => 'العنوان';

  @override
  String get length => 'الطول';

  @override
  String get letterSize => 'حروف';

  @override
  String get listingAudienceMismatch => 'هذا النوع غير متاح للفئة المختارة.';

  @override
  String get listingDeleted => 'تم حذف الإعلان.';

  @override
  String get listingPhotoRequired => 'أضف صورة واحدة على الأقل.';

  @override
  String get listingPhotosUploading => 'انتظر حتى ينتهي رفع الصور.';

  @override
  String get listingTitleLength => 'استخدم من 5 إلى 80 حرفًا.';

  @override
  String get liveListings => 'إعلانات معروضة';

  @override
  String get localBrand => 'علامة محلية';

  @override
  String get lookingForHint => 'مثال: جاكيت مقاس M، سنيكرز مقاس 42';

  @override
  String get lookingForLabel => 'ماذا تريد في المقابل؟';

  @override
  String get lookingForTitle => 'أبحث عن';

  @override
  String get makeOffer => 'قدّم عرضًا';

  @override
  String get materialTitle => 'الخامة';

  @override
  String get measureChest => 'الصدر';

  @override
  String get measureFootLength => 'طول القدم';

  @override
  String get measureInseam => 'طول الساق الداخلي';

  @override
  String get measureLength => 'الطول';

  @override
  String get measureSleeve => 'الكم';

  @override
  String get measureWaist => 'الخصر';

  @override
  String get measurementsHint => 'اختياري. يساعد المشترين على التأكد من المقاس.';

  @override
  String get measurementsTitle => 'القياسات';

  @override
  String get memberSince => 'عضو منذ';

  @override
  String memberSinceYear(int year) {
    return 'عضو منذ $year';
  }

  @override
  String get myListings => 'إعلاناتي';

  @override
  String get needsAttention => 'يحتاج إلى إكمال';

  @override
  String get negotiable => 'السعر قابل للتفاوض';

  @override
  String get noClosedListings => 'لا توجد صفقات منتهية بعد';

  @override
  String get noDrafts => 'لا توجد مسودات';

  @override
  String get noLiveListings => 'لم تعرض أي قطعة بعد';

  @override
  String get noLiveListingsBody => 'الملابس التي لم تعد ترتديها يمكن أن تجد بيتًا جديدًا اليوم.';

  @override
  String get noPausedListings => 'لا توجد إعلانات متوقفة';

  @override
  String get noRatingsYet => 'لا توجد تقييمات بعد';

  @override
  String get noSizeNeeded => 'هذا النوع بدون مقاس. يمكنك المتابعة.';

  @override
  String get notSet => 'غير محدد';

  @override
  String get openToOffers => 'منفتح على العروض';

  @override
  String get optional => 'اختياري';

  @override
  String get otherMaterialLabel => 'خامة أخرى';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get pausedBanner => 'متوقف مؤقتًا. مخفي من البحث حتى تستأنفه.';

  @override
  String get pendingReviewBanner => 'قيد المراجعة من فريقنا. سيُعرض قريبًا.';

  @override
  String photoCount(int count) {
    return '$count صور';
  }

  @override
  String photoPosition(int current, int total) {
    return '$current من $total';
  }

  @override
  String get photoTips =>
      'نصيحة: ضوء النهار، خلفية بسيطة، وصور قريبة للتيكت وأي عيوب تساعد على البيع أسرع.';

  @override
  String photosHint(int max) {
    return 'حتى $max. اضغط مطولًا واسحب لإعادة الترتيب؛ الأولى هي الغلاف.';
  }

  @override
  String get photosTitle => 'الصور';

  @override
  String get priceFree => 'مجانًا';

  @override
  String priceLabel(String currency) {
    return 'السعر ($currency)';
  }

  @override
  String priceOrExchange(String amount) {
    return '$amount · أو تبادل';
  }

  @override
  String get proposeExchange => 'اقترح تبادلًا';

  @override
  String get publish => 'انشر';

  @override
  String ratingSummary(String rating, int count) {
    return '★ $rating ($count)';
  }

  @override
  String ratingsCount(int count) {
    return '$count تقييمات';
  }

  @override
  String get resume => 'استئناف';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get sellerNoItems => 'لا توجد إعلانات معروضة حاليًا';

  @override
  String get share => 'مشاركة';

  @override
  String get shippingBuyerPays => 'المشتري يدفع';

  @override
  String get shippingPaidByTitle => 'من يدفع الشحن؟';

  @override
  String get shippingSellerPays => 'أنا أدفع';

  @override
  String shoeConversions(String uk, String usMen, String usWomen) {
    return 'تقريبًا UK $uk · US رجالي $usMen · US حريمي $usWomen';
  }

  @override
  String get shoes => 'أحذية';

  @override
  String get sizeGuide => 'دليل المقاسات';

  @override
  String get sizeGuideNote => 'دليل عام. تختلف المقاسات بين العلامات، لذا أضف القياسات إن أمكن.';

  @override
  String get sizeTitle => 'المقاس';

  @override
  String get statusActive => 'معروض';

  @override
  String get statusDraft => 'مسودة';

  @override
  String get statusExchanged => 'تم تبادلها';

  @override
  String get statusGivenAway => 'تم التبرع بها';

  @override
  String get statusHidden => 'مخفي';

  @override
  String get statusPaused => 'متوقف';

  @override
  String get statusPendingReview => 'قيد المراجعة';

  @override
  String get statusReserved => 'محجوز';

  @override
  String get statusSold => 'تم البيع';

  @override
  String get stepDetails => 'التفاصيل';

  @override
  String get stepLocation => 'الموقع';

  @override
  String stepOf(int current, int total, String name) {
    return 'الخطوة $current من $total · $name';
  }

  @override
  String get stepReview => 'المراجعة';

  @override
  String get styleTitle => 'الموسم والستايل';

  @override
  String get tabClosed => 'منتهية';

  @override
  String get tabDrafts => 'مسودات';

  @override
  String get tabLive => 'معروضة';

  @override
  String get tabPaused => 'متوقفة';

  @override
  String get untitledItem => 'قطعة بدون عنوان';

  @override
  String get uploadingPhoto => 'جارٍ رفع الصورة';

  @override
  String get usMen => 'US رجالي';

  @override
  String get usWomen => 'US حريمي';

  @override
  String useBrandAsTyped(String brand) {
    return 'استخدم \"$brand\"';
  }

  @override
  String viewCount(int count) {
    return '$count مشاهدة';
  }

  @override
  String get waist => 'الخصر';

  @override
  String youWillReceive(String amount) {
    return 'ستحصل على $amount';
  }

  @override
  String get feedNearby => 'بالقرب منك';

  @override
  String get feedNew => 'الجديد';

  @override
  String get feedForYou => 'مختار لك';

  @override
  String get areaNearYou => 'بالقرب منك';

  @override
  String areaNearCity(String city) {
    return 'بالقرب من $city';
  }

  @override
  String get areaEverywhere => 'في كل مكان';

  @override
  String get feedEmptyTitle => 'لا شيء هنا بعد';

  @override
  String get feedEmptyBody => 'تُضاف قطع جديدة كل يوم. جرّب نطاقًا أوسع أو عد قريبًا.';

  @override
  String distanceKm(String km) {
    return 'على بعد $km كم';
  }

  @override
  String get searchHint => 'ابحث عن ملابس، ماركات، أنواع';

  @override
  String get recentSearches => 'عمليات البحث الأخيرة';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get remove => 'إزالة';

  @override
  String get searchStartTitle => 'اعثر على قطعتك التالية';

  @override
  String get searchStartBody => 'ابحث بالماركة أو النوع أو ما تحتاجه.';

  @override
  String get browseAll => 'تصفّح كل القطع';

  @override
  String get suggestionCategory => 'نوع';

  @override
  String get suggestionBrand => 'ماركة';

  @override
  String searchFor(String query) {
    return 'ابحث عن \"$query\"';
  }

  @override
  String get filters => 'الفلاتر';

  @override
  String filtersCount(int count) {
    return 'الفلاتر ($count)';
  }

  @override
  String get sortBy => 'ترتيب';

  @override
  String get sortNearest => 'الأقرب';

  @override
  String get sortNewest => 'الأحدث';

  @override
  String get sortPriceAsc => 'السعر: من الأقل للأعلى';

  @override
  String get sortPriceDesc => 'السعر: من الأعلى للأقل';

  @override
  String get sortPopular => 'الأكثر رواجًا';

  @override
  String get noResultsTitle => 'لا توجد نتائج';

  @override
  String get noResultsBody => 'جرّب فلاتر أقل أو كلمة مختلفة.';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get saveSearch => 'حفظ البحث';

  @override
  String get saveSearchTitle => 'احفظ هذا البحث';

  @override
  String get saveSearchName => 'الاسم';

  @override
  String get saveSearchBody => 'سنخبرك عند وصول قطع جديدة مطابقة.';

  @override
  String get searchSaved => 'تم حفظ البحث. سنخبرك بالقطع الجديدة المطابقة.';

  @override
  String get filterCategory => 'النوع';

  @override
  String get filterAudience => 'لمن';

  @override
  String get filterSize => 'المقاس';

  @override
  String get filterMySizes => 'مقاساتي فقط';

  @override
  String get filterCondition => 'الحالة';

  @override
  String get filterDeal => 'نوع الصفقة';

  @override
  String get filterPrice => 'السعر';

  @override
  String get filterPriceMin => 'من';

  @override
  String get filterPriceMax => 'إلى';

  @override
  String get filterColor => 'اللون';

  @override
  String get filterMaterial => 'الخامة';

  @override
  String get filterBrand => 'الماركة';

  @override
  String get filterLocalBrands => 'الماركات المحلية فقط';

  @override
  String get filterDistance => 'المسافة';

  @override
  String distanceWithin(int km) {
    return 'في نطاق $km كم';
  }

  @override
  String get filterDelivery => 'التسليم';

  @override
  String get reset => 'إعادة ضبط';

  @override
  String showResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اعرض $count قطعة',
      many: 'اعرض $count قطعة',
      few: 'اعرض $count قطع',
      two: 'اعرض قطعتين',
      one: 'اعرض قطعة واحدة',
      zero: 'لا توجد قطع',
    );
    return '$_temp0';
  }

  @override
  String get showResults => 'اعرض النتائج';

  @override
  String get filtersLoadFailed => 'تعذّر تحميل بعض الفلاتر.';

  @override
  String get mapView => 'الخريطة';

  @override
  String get mapEmptyHere => 'لا توجد قطع في هذه المنطقة. صغّر الخريطة أو حرّكها.';

  @override
  String get mapLoadFailed => 'تعذّر تحميل القطع هنا.';

  @override
  String get mapApproximate => 'الدبابيس تُظهر منطقة تقريبية وليس العنوان الدقيق.';

  @override
  String get favorites => 'القطع المحفوظة';

  @override
  String get favoritesEmptyTitle => 'لا توجد قطع محفوظة بعد';

  @override
  String get favoritesEmptyBody => 'اضغط على القلب في أي قطعة تعجبك لتجدها هنا لاحقًا.';

  @override
  String get addFavorite => 'حفظ';

  @override
  String get removeFavorite => 'إزالة من المحفوظات';

  @override
  String get savedSearches => 'عمليات البحث المحفوظة';

  @override
  String get savedSearchesEmptyTitle => 'لا توجد عمليات بحث محفوظة';

  @override
  String get savedSearchesEmptyBody => 'احفظ بحثًا من النتائج لتصلك تنبيهات بالقطع الجديدة.';

  @override
  String get newItemAlerts => 'تنبيهات القطع الجديدة';

  @override
  String get savedSearchDeleted => 'تم حذف البحث';

  @override
  String get similarItems => 'قطع مشابهة بالقرب منك';

  @override
  String get searchEverything => 'كل شيء';

  @override
  String get navInbox => 'الرسائل';

  @override
  String get inboxMessages => 'المحادثات';

  @override
  String get inboxOffers => 'العروض';

  @override
  String get inboxEmptyTitle => 'لا توجد رسائل بعد';

  @override
  String get inboxEmptyBody => 'عندما تراسل عضوًا أو يصلك عرض، سيظهر هنا.';

  @override
  String get inboxSignIn => 'سجّل الدخول لترى رسائلك وعروضك.';

  @override
  String get dealsBuying => 'مشترياتي';

  @override
  String get dealsSelling => 'مبيعاتي';

  @override
  String get dealsOpen => 'النشطة';

  @override
  String get dealsClosed => 'المنتهية';

  @override
  String get dealsEmptyTitle => 'لا توجد عروض هنا';

  @override
  String get dealsEmptyBody => 'العروض التي ترسلها أو تستقبلها تظهر هنا.';

  @override
  String get chatHint => 'اكتب رسالة';

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatSendPhoto => 'أرسل صورة';

  @override
  String get chatTyping => 'يكتب...';

  @override
  String get chatSeen => 'تمت القراءة';

  @override
  String get chatContactHidden => 'أرقام الهواتف والروابط تظهر بعد قبول الصفقة.';

  @override
  String get chatBlocked => 'لا يمكنك مراسلة هذا العضو.';

  @override
  String get chatEmpty => 'ألقِ التحية واسأل عن أي شيء يخص القطعة.';

  @override
  String get chatNotSent => 'لم تُرسل';

  @override
  String get chatRetry => 'إعادة المحاولة';

  @override
  String get chatDiscard => 'حذف';

  @override
  String get chatPhoto => 'صورة';

  @override
  String get appCredit => 'v1 من تطوير caydro';

  @override
  String get inboxPickTitle => 'اختر محادثة';

  @override
  String get inboxPickBody => 'تظهر رسائلك هنا.';

  @override
  String get meetingWaiting => 'في انتظار رد العضو الآخر';

  @override
  String get meetingMeetHere => 'نلتقي هنا؟';

  @override
  String get chatToday => 'اليوم';

  @override
  String get chatYesterday => 'أمس';

  @override
  String get chatNewMessages => 'رسائل جديدة';

  @override
  String get chatJumpToLatest => 'انتقل إلى أحدث رسالة';

  @override
  String get chatCopied => 'تم نسخ الرسالة';

  @override
  String get chatStartAvailable => 'هل ما زالت متاحة؟';

  @override
  String get chatStartCondition => 'هل بها أي عيوب أو بقع؟';

  @override
  String get chatStartPrice => 'هل السعر قابل للتفاوض؟';

  @override
  String get chatStartMeet => 'أين يمكننا أن نلتقي؟';

  @override
  String get meetingPlace => 'مكان اللقاء';

  @override
  String get meetingSuggest => 'اقترح مكانًا للقاء';

  @override
  String get meetingPickTitle => 'أين تلتقيان؟';

  @override
  String get meetingSuggestHere => 'اقترح هذا المكان';

  @override
  String get meetingSafety => 'اختر مكانًا عامًا مزدحمًا. ما تختاره هنا يظهر للعضو الآخر.';

  @override
  String get meetingPinned => 'تم الاتفاق على مكان اللقاء';

  @override
  String get meetingPointOnMap => 'نقطة على الخريطة';

  @override
  String get meetingAccept => 'موافق';

  @override
  String get meetingDecline => 'رفض';

  @override
  String get meetingWithdraw => 'سحب الاقتراح';

  @override
  String get meetingChange => 'اقترح مكانًا آخر';

  @override
  String get meetingRemove => 'إزالة';

  @override
  String get meetingDirections => 'الاتجاهات';

  @override
  String get meetingYouSuggested => 'اقترحت مكانًا للقاء';

  @override
  String get meetingYouAccepted => 'وافقت على مكان اللقاء';

  @override
  String get meetingYouDeclined => 'رفضت مكان اللقاء';

  @override
  String get meetingYouWithdrew => 'سحبت اقتراحك';

  @override
  String get meetingYouRemoved => 'أزلت مكان اللقاء';

  @override
  String meetingTheySuggested(String name) {
    return 'اقتراح مكان لقاء من $name';
  }

  @override
  String meetingTheyAccepted(String name) {
    return 'تمت الموافقة على مكان اللقاء من $name';
  }

  @override
  String meetingTheyDeclined(String name) {
    return 'تم رفض مكان اللقاء من $name';
  }

  @override
  String meetingTheyWithdrew(String name) {
    return 'تم سحب اقتراح $name';
  }

  @override
  String meetingTheyRemoved(String name) {
    return 'تمت إزالة مكان اللقاء من $name';
  }

  @override
  String get block => 'حظر';

  @override
  String get unblock => 'إلغاء الحظر';

  @override
  String blockTitle(String name) {
    return 'حظر $name؟';
  }

  @override
  String get blockBody => 'لن يرى أحدكما قطع الآخر أو رسائله.';

  @override
  String get viewItem => 'عرض القطعة';

  @override
  String get viewDeal => 'عرض الصفقة';

  @override
  String get messageMember => 'مراسلة';

  @override
  String get dealKindPurchase => 'شراء';

  @override
  String get dealKindOffer => 'عرض سعر';

  @override
  String get dealKindExchange => 'تبادل';

  @override
  String get dealKindRequest => 'طلب قطعة مجانية';

  @override
  String get dealStatusPending => 'في انتظار الرد';

  @override
  String get dealStatusCountered => 'عرض مقابل';

  @override
  String get dealStatusAccepted => 'مقبولة';

  @override
  String get dealStatusScheduled => 'تم ترتيب التسليم';

  @override
  String get dealStatusShipped => 'تم الشحن';

  @override
  String get dealStatusCompleted => 'مكتملة';

  @override
  String get dealStatusDeclined => 'مرفوضة';

  @override
  String get dealStatusExpired => 'منتهية';

  @override
  String get dealStatusCancelled => 'ملغاة';

  @override
  String cardOpenedPurchase(String amount) {
    return 'يريد الشراء بـ $amount';
  }

  @override
  String cardOpenedOffer(String amount) {
    return 'عرض $amount';
  }

  @override
  String cardOpenedExchange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة',
      few: '$count قطع',
      two: 'قطعتان',
      one: 'قطعة واحدة',
    );
    return 'اقترح تبادلًا: $_temp0';
  }

  @override
  String get cardOpenedRequest => 'طلب هذه القطعة';

  @override
  String cardCounteredAmount(String amount) {
    return 'عرض مقابل: $amount';
  }

  @override
  String get cardCounteredExchange => 'عدّل التبادل';

  @override
  String get cardAccepted => 'تم قبول الصفقة';

  @override
  String get cardDeclined => 'تم الرفض';

  @override
  String get cardCancelled => 'تم إلغاء الصفقة';

  @override
  String get cardScheduled => 'تم ترتيب التسليم';

  @override
  String get cardShipped => 'تم الشحن';

  @override
  String get cardReceived => 'أكّد استلام القطعة';

  @override
  String get cardCompleted => 'اكتملت الصفقة';

  @override
  String get cardExpired => 'انتهت مدة العرض';

  @override
  String get cardUnavailable => 'ذهبت القطعة لصفقة أخرى';

  @override
  String topUpByBuyer(String amount) {
    return '+ $amount فرق يدفعه المشتري';
  }

  @override
  String topUpBySeller(String amount) {
    return '+ $amount فرق يدفعه البائع';
  }

  @override
  String get dealYourTurn => 'دورك في الرد';

  @override
  String dealWaitingFor(String name) {
    return 'في انتظار $name';
  }

  @override
  String dealAnswerBy(String date) {
    return 'الرد قبل $date';
  }

  @override
  String get dealTheirItem => 'القطعة';

  @override
  String get dealOfferedItems => 'المعروض للتبادل';

  @override
  String get dealTerms => 'الشروط';

  @override
  String get dealPrice => 'السعر';

  @override
  String get dealMessage => 'الرسالة';

  @override
  String get dealTimeline => 'السجل';

  @override
  String get dealHandover => 'التسليم';

  @override
  String get dealPayCash => 'نقدًا عند المقابلة';

  @override
  String get dealPayInApp => 'الدفع داخل التطبيق (محمي)';

  @override
  String get dealPayInAppSoon => 'الدفع داخل التطبيق قريبًا.';

  @override
  String get dealCashNotProtected => 'الدفع النقدي لا تشمله حماية المشتري.';

  @override
  String get actionAccept => 'قبول';

  @override
  String get actionDecline => 'رفض';

  @override
  String get actionCounter => 'عرض مقابل';

  @override
  String get actionCancelDeal => 'إلغاء الصفقة';

  @override
  String get actionWithdraw => 'سحب العرض';

  @override
  String get actionArrange => 'ترتيب التسليم';

  @override
  String get actionChangeArrangement => 'تغيير التسليم';

  @override
  String get actionMarkShipped => 'تعليم كمشحونة';

  @override
  String get actionConfirmReceived => 'استلمت القطعة';

  @override
  String get actionReview => 'قيّم الصفقة';

  @override
  String get actionChat => 'المحادثة';

  @override
  String get declineTitle => 'رفض هذا العرض؟';

  @override
  String get cancelDealTitle => 'إلغاء هذه الصفقة؟';

  @override
  String get cancelDealBody => 'تعود أي قطع محجوزة للعرض.';

  @override
  String get cancelReasonHint => 'السبب (اختياري)';

  @override
  String get receivedTitle => 'هل استلمت القطعة؟';

  @override
  String get receivedBody => 'أكّد فقط بعد فحصها. هذا يُكمل دورك في الصفقة.';

  @override
  String get keep => 'تراجع';

  @override
  String get confirm => 'تأكيد';

  @override
  String get arrangeTitle => 'كيف سيتم التسليم؟';

  @override
  String get arrangePayment => 'الدفع';

  @override
  String get arrangeNoteHint => 'المكان والوقت، مثال: السبت 5 مساءً، بوابة 5 بالمول';

  @override
  String get shippingBuyerPaysShort => 'المشتري يدفع الشحن';

  @override
  String get shippingSellerPaysShort => 'البائع يدفع الشحن';

  @override
  String get reviewTitle => 'كيف كانت التجربة؟';

  @override
  String get reviewHint => 'ملاحظة قصيرة (اختياري)';

  @override
  String get reviewSend => 'إرسال التقييم';

  @override
  String ratingStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نجمة',
      few: '$count نجوم',
      two: 'نجمتان',
      one: 'نجمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get doneAccepted => 'تم قبول الصفقة وحجز القطع.';

  @override
  String get doneDeclined => 'تم رفض العرض.';

  @override
  String get doneCancelled => 'تم إلغاء الصفقة.';

  @override
  String get doneScheduled => 'تم ترتيب التسليم.';

  @override
  String get doneShipped => 'تم التعليم كمشحونة.';

  @override
  String get doneReceived => 'شكرًا على التأكيد.';

  @override
  String get doneReviewed => 'شكرًا على تقييمك.';

  @override
  String get safetyTitle => 'حافظ على سلامتك عند المقابلة';

  @override
  String get safetyPublic => 'قابل في مكان عام مزدحم، ونهارًا إن أمكن.';

  @override
  String get safetyCheck => 'افحص القطعة قبل التأكيد أو الدفع.';

  @override
  String get safetyInApp => 'اجعل المحادثات والمدفوعات داخل FitWear.';

  @override
  String get safetyOk => 'فهمت';

  @override
  String get composerPurchase => 'شراء هذه القطعة';

  @override
  String get composerOffer => 'قدّم عرضًا';

  @override
  String get composerExchange => 'اقترح تبادلًا';

  @override
  String get composerRequest => 'اطلب هذه القطعة';

  @override
  String get composerCounter => 'عرض مقابل';

  @override
  String get composerYourOffer => 'عرضك';

  @override
  String composerListedAt(String price) {
    return 'السعر المعروض $price';
  }

  @override
  String get composerPurchaseNote => 'يؤكد البائع، ثم ترتبان التسليم معًا.';

  @override
  String get composerRequestNote => 'أخبر المالك لماذا تريدها. هو من يختار.';

  @override
  String composerPickItems(int max) {
    return 'اختر حتى $max من قطعك';
  }

  @override
  String get composerNoItems => 'ليست لديك قطع معروضة لتقدمها بعد.';

  @override
  String get composerListItem => 'اعرض قطعة';

  @override
  String get composerTopUp => 'فرق نقدي (اختياري)';

  @override
  String get composerWhoAdds => 'من يدفع الفرق؟';

  @override
  String get composerIAdd => 'أنا أدفعه';

  @override
  String get composerTheyAdd => 'الطرف الآخر يدفعه';

  @override
  String get composerMessage => 'أضف رسالة (اختياري)';

  @override
  String get composerSend => 'إرسال';

  @override
  String get composerAmountMissing => 'أدخل مبلغًا.';

  @override
  String get composerAmountTooHigh => 'لا يمكن أن يزيد العرض عن السعر.';

  @override
  String get composerItemsMissing => 'اختر قطعة واحدة على الأقل من قطعك.';

  @override
  String get composerPayerMissing => 'اختر من يدفع الفرق.';

  @override
  String get composerSent => 'تم الإرسال. سنخبرك عند الرد.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsEmptyTitle => 'لا جديد حاليًا';

  @override
  String get notificationsEmptyBody => 'العروض والردود ونتائج البحث المحفوظ تظهر هنا.';

  @override
  String notifOfferReceived(String name, String item) {
    return 'أرسل $name عرضًا على $item';
  }

  @override
  String notifCountered(String name, String item) {
    return 'رد $name على العرض لـ $item';
  }

  @override
  String notifAccepted(String name, String item) {
    return 'قبل $name الصفقة على $item';
  }

  @override
  String notifDeclined(String name, String item) {
    return 'رفض $name الصفقة على $item';
  }

  @override
  String notifCancelled(String name, String item) {
    return 'ألغى $name الصفقة على $item';
  }

  @override
  String notifScheduled(String name, String item) {
    return 'رتّب $name تسليم $item';
  }

  @override
  String notifShipped(String item) {
    return '$item في الطريق إليك';
  }

  @override
  String notifReceived(String name) {
    return 'أكّد $name استلام قطعته';
  }

  @override
  String notifCompleted(String item) {
    return 'اكتملت صفقة $item. قيّمها الآن.';
  }

  @override
  String notifExpired(String item) {
    return 'انتهت مدة العرض على $item';
  }

  @override
  String notifUnavailable(String item) {
    return 'ذهبت $item لصفقة أخرى';
  }

  @override
  String notifSavedSearch(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة جديدة تطابق',
      few: '$count قطع جديدة تطابق',
      two: 'قطعتان جديدتان تطابقان',
      one: 'قطعة جديدة تطابق',
    );
    return '$_temp0 \"$name\"';
  }

  @override
  String get someone => 'أحد الأعضاء';

  @override
  String get reviewsTitle => 'التقييمات';

  @override
  String get reviewsEmpty => 'لا توجد تقييمات بعد';

  @override
  String get seeReviews => 'عرض التقييمات';

  @override
  String get dealStatusAwaitingPayment => 'في انتظار الدفع';

  @override
  String get dealStatusDisputed => 'قيد النزاع';

  @override
  String get cardPaid => 'تم الدفع. المبلغ محجوز لدى FitWear';

  @override
  String get cardDisputed => 'تم فتح نزاع';

  @override
  String get cardDisputeWithdrawn => 'تم سحب النزاع';

  @override
  String get cardDisputeResolved => 'تم الفصل في النزاع';

  @override
  String get actionPay => 'ادفع بأمان';

  @override
  String actionPayAmount(String amount) {
    return 'ادفع $amount بأمان';
  }

  @override
  String get actionDispute => 'الإبلاغ عن مشكلة';

  @override
  String get actionWithdrawDispute => 'سحب النزاع';

  @override
  String get withdrawDisputeTitle => 'سحب النزاع؟';

  @override
  String get doneDisputed => 'تم فتح النزاع. يبقى المبلغ محجوزًا حتى يقرر فريقنا.';

  @override
  String get doneDisputeWithdrawn => 'تم سحب النزاع.';

  @override
  String get paymentTitle => 'الدفع';

  @override
  String get paymentProtection => 'حماية المشتري';

  @override
  String get paymentTotal => 'الإجمالي';

  @override
  String get paymentRefundedAmount => 'المسترد';

  @override
  String get paymentHeldPayer => 'تم الدفع. يحتفظ FitWear بالمبلغ حتى تؤكد استلام القطعة.';

  @override
  String get paymentHeldPayee => 'تم الدفع. ستحصل على المبلغ بعد تأكيد المشتري.';

  @override
  String get paymentReleased => 'تم تحويل المبلغ إلى محفظة البائع.';

  @override
  String get paymentRefunded => 'تم استرداد المبلغ.';

  @override
  String get paymentPending => 'في انتظار إتمام الدفع.';

  @override
  String get disputeTitle => 'ما المشكلة؟';

  @override
  String get disputeNote => 'يبقى المبلغ محجوزًا بينما يراجع فريقنا المحادثة والصور.';

  @override
  String get disputeNotReceived => 'لم أستلمها';

  @override
  String get disputeNotAsDescribed => 'ليست كما في الوصف';

  @override
  String get disputeWrongSize => 'مقاس خاطئ';

  @override
  String get disputeCounterfeit => 'مقلدة';

  @override
  String get disputeOther => 'شيء آخر';

  @override
  String get disputeDetailsHint => 'ماذا حدث؟';

  @override
  String get disputeSend => 'فتح نزاع';

  @override
  String get disputeUnderReview => 'يراجع فريقنا الأمر.';

  @override
  String notifPaid(String item) {
    return 'مبلغ $item محجوز بأمان';
  }

  @override
  String notifDisputed(String name, String item) {
    return 'فتح $name نزاعًا على $item';
  }

  @override
  String notifDisputeWithdrawn(String name, String item) {
    return 'سحب $name النزاع على $item';
  }

  @override
  String notifDisputeResolved(String item) {
    return 'تم الفصل في النزاع على $item';
  }

  @override
  String get walletTitle => 'المحفظة';

  @override
  String get walletAvailable => 'المتاح';

  @override
  String walletPending(String amount) {
    return '$amount محجوز حتى يؤكد المشترون';
  }

  @override
  String get walletWithdraw => 'سحب';

  @override
  String walletMinimum(String amount) {
    return 'يمكنك السحب بدءًا من $amount.';
  }

  @override
  String get walletPayouts => 'عمليات السحب';

  @override
  String get walletHistory => 'السجل';

  @override
  String get walletHistoryEmpty => 'لا توجد حركات بعد.';

  @override
  String get walletMore => 'عرض المزيد';

  @override
  String get walletEntrySale => 'دفعة مبيعات';

  @override
  String get walletEntryPayout => 'سحب';

  @override
  String get walletEntryPayoutReturned => 'استرجاع سحب';

  @override
  String get walletEntryOther => 'تسوية';

  @override
  String walletAvailableAmount(String amount) {
    return 'المتاح: $amount';
  }

  @override
  String get payoutRequested => 'مطلوب';

  @override
  String get payoutApproved => 'معتمد';

  @override
  String get payoutPaid => 'تم التحويل';

  @override
  String get payoutRejected => 'مرفوض';

  @override
  String get payoutFailed => 'فشل';

  @override
  String get payoutAmount => 'المبلغ';

  @override
  String get payoutAll => 'الكل';

  @override
  String payoutAmountError(String minimum) {
    return 'من $minimum وحتى رصيدك المتاح.';
  }

  @override
  String payoutYouReceive(String net, String fee) {
    return 'ستستلم $net بعد رسوم $fee.';
  }

  @override
  String get payoutMobileWallet => 'محفظة هاتف';

  @override
  String get payoutBank => 'حساب بنكي';

  @override
  String get payoutAccountName => 'اسم صاحب الحساب';

  @override
  String get payoutWalletPhone => 'رقم المحفظة';

  @override
  String get payoutBankName => 'البنك';

  @override
  String get payoutIban => 'رقم الآيبان';

  @override
  String get payoutRequired => 'مطلوب';

  @override
  String get payoutPhoneError => 'أدخل رقم هاتف مصري.';

  @override
  String get payoutIbanError => 'الآيبان المصري يبدأ بـ EG ومكوّن من 29 خانة.';

  @override
  String get payoutReviewNote => 'تتم مراجعة أول عمليات سحب من فريقنا قبل التحويل.';

  @override
  String get payoutSent => 'تم طلب السحب. سنخبرك عند التحويل.';

  @override
  String get invoicesTitle => 'الإيصالات والفواتير';

  @override
  String get invoicesEmpty => 'لا توجد إيصالات بعد';

  @override
  String get invoiceReceipt => 'إيصال دفع';

  @override
  String get invoiceCommission => 'فاتورة عمولة';

  @override
  String get report => 'إبلاغ';

  @override
  String get reportTitle => 'ما المشكلة؟';

  @override
  String get reportFakeItem => 'مزيفة أو مقلدة';

  @override
  String get reportWrongDetails => 'مقاس أو حالة غير صحيحة';

  @override
  String get reportScam => 'احتيال';

  @override
  String get reportOffensive => 'مسيء';

  @override
  String get reportProhibited => 'قطعة محظورة';

  @override
  String get reportSpam => 'رسائل مزعجة';

  @override
  String get reportOther => 'شيء آخر';

  @override
  String get reportDetailsHint => 'أي تفاصيل تساعد فريقنا (اختياري)';

  @override
  String get reportSend => 'إرسال البلاغ';

  @override
  String get reportThanks => 'شكرًا لإبلاغنا. سيراجع فريقنا الأمر.';

  @override
  String get blockedMembers => 'الأعضاء المحظورون';

  @override
  String get blockedEmpty => 'لم تحظر أحدًا';

  @override
  String get moderationPending => 'يراجع فريقنا هذا الإعلان. سيظهر بعد الموافقة.';

  @override
  String get moderationHidden => 'أخفى فريقنا هذا الإعلان.';

  @override
  String get moderationHiddenReported =>
      'أبلغ عدة أعضاء عن هذا الإعلان. هو مخفي حتى يراجعه فريقنا.';

  @override
  String moderationHiddenReason(String reason) {
    return 'أخفاه فريقنا: $reason';
  }
}
