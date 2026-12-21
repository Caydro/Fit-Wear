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

  @override
  String get aboutSection => 'About';

  @override
  String get acceptTerms => 'I agree to the Terms of use and the Privacy policy';

  @override
  String get acceptTermsRequired => 'Please accept to continue.';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get accountSection => 'Account';

  @override
  String get addPlace => 'Add a place';

  @override
  String get addressDetails => 'Details (optional)';

  @override
  String get addressDetailsHint => 'Building, floor, landmark';

  @override
  String get allowLocation => 'Allow location';

  @override
  String get appVersion => 'App version';

  @override
  String get audienceBaby => 'Baby';

  @override
  String get audienceBoys => 'Boys';

  @override
  String get audienceGirls => 'Girls';

  @override
  String get audienceMen => 'Men';

  @override
  String get audienceUnisex => 'Unisex';

  @override
  String get audienceWomen => 'Women';

  @override
  String get bioHint => 'What do you like to wear and swap?';

  @override
  String get bioLabel => 'About you';

  @override
  String get cancel => 'Cancel';

  @override
  String get changeNumber => 'Change number';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get chooseCityInstead => 'Choose my city instead';

  @override
  String get chooseCityTitle => 'Choose your city';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get chooseLanguageBody => 'You can change this any time in Settings.';

  @override
  String get chooseLanguageTitle => 'Choose your language';

  @override
  String get cityLabel => 'City';

  @override
  String get codeLabel => 'Code';

  @override
  String get completeProfileSubtitle => 'Tell other members what to call you.';

  @override
  String get completeProfileTitle => 'Almost there';

  @override
  String get confirmLocation => 'Confirm location';

  @override
  String get continueAction => 'Continue';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithPhone => 'Continue with phone';

  @override
  String get createAccount => 'Create account';

  @override
  String get defaultPlace => 'Default';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountAction => 'Delete my account';

  @override
  String get deleteAccountBody =>
      'Deleting your account removes your profile, sizes and saved places and signs you out on every device. This cannot be undone.';

  @override
  String get deleteAccountConfirm => 'I understand this cannot be undone';

  @override
  String deletePlaceTitle(String label) {
    return 'Delete \"$label\"?';
  }

  @override
  String documentVersion(int version) {
    return 'Version $version';
  }

  @override
  String get downloadData => 'Download my data';

  @override
  String get edit => 'Edit';

  @override
  String get editPlace => 'Edit place';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get emailLabel => 'Email';

  @override
  String get exportPreparing => 'Preparing your data… tap to check';

  @override
  String get fieldRequired => 'This field is required.';

  @override
  String get findingPlace => 'Finding this place…';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotSubtitle => 'We will email you a 6-digit code.';

  @override
  String get forgotTitle => 'Reset your password';

  @override
  String get getStarted => 'Get started';

  @override
  String get guestBody => 'Sign in to list items, make offers and chat safely with other members.';

  @override
  String get guestTitle => 'Join FitWear';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get legalNoteAnd => ' and the ';

  @override
  String get legalNotePrefix => 'By continuing you agree to the ';

  @override
  String get locationDenied => 'Location access is off. You can still move the map yourself.';

  @override
  String get locationExplainBody =>
      'We use your location to show clothes near you and sort by distance. Other members never see your exact location.';

  @override
  String get locationExplainTitle => 'Find clothes near you';

  @override
  String get locationLabel => 'Location';

  @override
  String get locationServiceOff => 'Location is turned off on this phone.';

  @override
  String get makeDefault => 'Make default';

  @override
  String get moreActions => 'More actions';

  @override
  String get moreSection => 'More';

  @override
  String get mySizes => 'My sizes';

  @override
  String get mySizesHelp => 'Tap the sizes you wear. Your feed and filters will show these first.';

  @override
  String get mySizesSubtitle => 'Used to show items that fit you';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameTooShort => 'Enter at least 2 characters.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get next => 'Next';

  @override
  String get noCitiesFound => 'No cities match your search.';

  @override
  String get noPlacesBody => 'Save Home or Work to list items and meet up faster.';

  @override
  String get noPlacesFound => 'No places found.';

  @override
  String get noPlacesTitle => 'No saved places yet';

  @override
  String get notAdded => 'Not added';

  @override
  String get onboardingExchangeBody =>
      'Swap for something you love, sell for cash, or give it away.';

  @override
  String get onboardingExchangeTitle => 'Exchange, sell or give away';

  @override
  String get onboardingListBody =>
      'Clothes and shoes that no longer fit can find a new home in minutes.';

  @override
  String get onboardingListTitle => 'Give your clothes a second life';

  @override
  String get onboardingSafeBody => 'Verified members, ratings and protected in-app payments.';

  @override
  String get onboardingSafeTitle => 'Deal safely';

  @override
  String get openSettings => 'Open settings';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String get otpFieldLabel => '6-digit code';

  @override
  String otpSubtitle(String phone) {
    return 'Enter the code we sent to $phone';
  }

  @override
  String get otpTitle => 'Enter the code';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordRules => 'At least 8 characters with letters and numbers.';

  @override
  String get phoneHint => '01X XXXX XXXX';

  @override
  String get phoneInvalid => 'Enter a valid mobile number.';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneSmsNote => 'We will send you a one-time code by SMS. Standard rates may apply.';

  @override
  String get phoneSubtitle => 'We will text you a code to sign in or create your account.';

  @override
  String get phoneTitle => 'Your phone number';

  @override
  String get phoneVerifiedBadge => 'Phone verified';

  @override
  String get phoneVerifiedMessage => 'Your phone number is verified.';

  @override
  String get pickLocationTitle => 'Choose location';

  @override
  String get pickOnMap => 'Pick on the map';

  @override
  String get pickOnMapRequired => 'Choose the location on the map.';

  @override
  String get placeHome => 'Home';

  @override
  String get placeName => 'Name';

  @override
  String get placePrivacyNote =>
      'Only you see this exact point. Other members see the area name only.';

  @override
  String get placeWork => 'Work';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get prohibitedItems => 'Prohibited items';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get requestDataCopy => 'Get a copy of my data';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get resetPassword => 'Set new password';

  @override
  String resetSubtitle(String email) {
    return 'Enter the code we emailed to $email and choose a new password.';
  }

  @override
  String get resetTitle => 'Check your email';

  @override
  String get save => 'Save';

  @override
  String get savedPlaces => 'Saved places';

  @override
  String get searchCities => 'Search cities';

  @override
  String get searchPlaces => 'Search for a place';

  @override
  String get selectedPoint => 'Selected point';

  @override
  String get sendCode => 'Send code';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get showPassword => 'Show password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInOrJoin => 'Sign in or create account';

  @override
  String get signInSubtitle => 'Exchange and sell clothes with people near you.';

  @override
  String get signInTitle => 'Welcome to FitWear';

  @override
  String get signInWithEmail => 'Sign in with email';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out of FitWear?';

  @override
  String get sizesSaved => 'Your sizes are saved.';

  @override
  String get skip => 'Skip';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get unnamedMember => 'FitWear member';

  @override
  String get useAnotherEmail => 'Use another email';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get verifyPhoneAction => 'Verify phone';

  @override
  String get verifyPhoneCalloutBody =>
      'A verified phone is needed to list items, chat and make offers.';

  @override
  String get verifyPhoneCalloutTitle => 'Verify your phone';

  @override
  String get verifyPhoneSubtitle => 'We will text a code to confirm this number is yours.';

  @override
  String get verifyPhoneTitle => 'Verify your phone';

  @override
  String get yourData => 'Your data';
}
