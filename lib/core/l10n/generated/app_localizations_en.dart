// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FitWear';

  @override
  String get appTagline => 'Clothes Exchange';

  @override
  String get wordmarkFit => 'Fit';

  @override
  String get wordmarkWear => 'Wear';

  @override
  String get loadingLabel => 'Loading';

  @override
  String get retry => 'Try again';

  @override
  String get close => 'Close';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navSell => 'Add item';

  @override
  String get navDeals => 'Deals';

  @override
  String get navProfile => 'Profile';

  @override
  String upcomingSectionTitle(String section) {
    return '$section is on its way';
  }

  @override
  String get upcomingSectionBody => 'This part of FitWear opens in a coming update.';

  @override
  String get errorNetwork => 'No internet connection. Check your connection and try again.';

  @override
  String get errorTimeout => 'The connection is slow. Please try again.';

  @override
  String get errorServer => 'Something went wrong on our side. Please try again later.';

  @override
  String get errorUnauthorized => 'Your session has ended. Please sign in again.';

  @override
  String get errorForbidden => 'You are not allowed to do this.';

  @override
  String get errorNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get errorConflict => 'This was changed by someone else. Refresh and try again.';

  @override
  String get errorValidation => 'Please check the highlighted fields.';

  @override
  String errorRateLimited(int seconds) {
    return 'Too many attempts. Please wait $seconds seconds.';
  }

  @override
  String get errorRateLimitedShort => 'Too many attempts. Please wait a moment.';

  @override
  String get errorServiceUnavailable =>
      'FitWear is temporarily unavailable. We\'ll be back shortly.';

  @override
  String get errorCache => 'Saved data couldn\'t be read.';

  @override
  String get errorUnknown => 'Something unexpected happened. Please try again.';

  @override
  String get offlineBanner => 'You\'re offline. Some content may be out of date.';

  @override
  String get startupFailedTitle => 'We couldn\'t start FitWear';

  @override
  String get forceUpdateTitle => 'Update required';

  @override
  String get forceUpdateBody =>
      'This version of FitWear is no longer supported. Please update to keep exchanging and selling safely.';

  @override
  String get forceUpdateAction => 'Update now';

  @override
  String get maintenanceTitle => 'We\'re improving FitWear';

  @override
  String get maintenanceBody => 'The app is under maintenance. Please check back soon.';

  @override
  String get designGalleryTitle => 'Design system';

  @override
  String get designGalleryOpen => 'Open design system';

  @override
  String get galleryColors => 'Colours';

  @override
  String get galleryTypography => 'Typography';

  @override
  String get galleryButtons => 'Buttons';

  @override
  String get galleryLoaders => 'Loaders';

  @override
  String get galleryStates => 'Screen states';

  @override
  String get galleryPrimaryButton => 'Make an offer';

  @override
  String get gallerySecondaryButton => 'Propose exchange';

  @override
  String get galleryTextButton => 'View details';

  @override
  String get galleryEmptyTitle => 'No items nearby yet';

  @override
  String get galleryEmptyBody => 'Widen the distance to see more clothes around you.';

  @override
  String get galleryEmptyAction => 'Widen distance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';
}
