import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'FitWear'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Clothes Exchange'**
  String get appTagline;

  /// First half of the brand wordmark. Keep in Latin letters.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get wordmarkFit;

  /// No description provided for @wordmarkWear.
  ///
  /// In en, this message translates to:
  /// **'Wear'**
  String get wordmarkWear;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navSell.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get navSell;

  /// No description provided for @navDeals.
  ///
  /// In en, this message translates to:
  /// **'Deals'**
  String get navDeals;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @upcomingSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'{section} is on its way'**
  String upcomingSectionTitle(String section);

  /// No description provided for @upcomingSectionBody.
  ///
  /// In en, this message translates to:
  /// **'This part of FitWear opens in a coming update.'**
  String get upcomingSectionBody;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The connection is slow. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to do this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This was changed by someone else. Refresh and try again.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the highlighted fields.'**
  String get errorValidation;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait {seconds} seconds.'**
  String errorRateLimited(int seconds);

  /// No description provided for @errorRateLimitedShort.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment.'**
  String get errorRateLimitedShort;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'FitWear is temporarily unavailable. We\'ll be back shortly.'**
  String get errorServiceUnavailable;

  /// No description provided for @errorCache.
  ///
  /// In en, this message translates to:
  /// **'Saved data couldn\'t be read.'**
  String get errorCache;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened. Please try again.'**
  String get errorUnknown;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Some content may be out of date.'**
  String get offlineBanner;

  /// No description provided for @startupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t start FitWear'**
  String get startupFailedTitle;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'This version of FitWear is no longer supported. Please update to keep exchanging and selling safely.'**
  String get forceUpdateBody;

  /// No description provided for @forceUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get forceUpdateAction;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'We\'re improving FitWear'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'The app is under maintenance. Please check back soon.'**
  String get maintenanceBody;

  /// No description provided for @designGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Design system'**
  String get designGalleryTitle;

  /// No description provided for @designGalleryOpen.
  ///
  /// In en, this message translates to:
  /// **'Open design system'**
  String get designGalleryOpen;

  /// No description provided for @galleryColors.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get galleryColors;

  /// No description provided for @galleryTypography.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get galleryTypography;

  /// No description provided for @galleryButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get galleryButtons;

  /// No description provided for @galleryLoaders.
  ///
  /// In en, this message translates to:
  /// **'Loaders'**
  String get galleryLoaders;

  /// No description provided for @galleryStates.
  ///
  /// In en, this message translates to:
  /// **'Screen states'**
  String get galleryStates;

  /// No description provided for @galleryPrimaryButton.
  ///
  /// In en, this message translates to:
  /// **'Make an offer'**
  String get galleryPrimaryButton;

  /// No description provided for @gallerySecondaryButton.
  ///
  /// In en, this message translates to:
  /// **'Propose exchange'**
  String get gallerySecondaryButton;

  /// No description provided for @galleryTextButton.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get galleryTextButton;

  /// No description provided for @galleryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No items nearby yet'**
  String get galleryEmptyTitle;

  /// No description provided for @galleryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Widen the distance to see more clothes around you.'**
  String get galleryEmptyBody;

  /// No description provided for @galleryEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Widen distance'**
  String get galleryEmptyAction;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of use and the Privacy policy'**
  String get acceptTerms;

  /// No description provided for @acceptTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept to continue.'**
  String get acceptTermsRequired;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @addPlace.
  ///
  /// In en, this message translates to:
  /// **'Add a place'**
  String get addPlace;

  /// No description provided for @addressDetails.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get addressDetails;

  /// No description provided for @addressDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Building, floor, landmark'**
  String get addressDetailsHint;

  /// No description provided for @allowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get allowLocation;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @audienceBaby.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get audienceBaby;

  /// No description provided for @audienceBoys.
  ///
  /// In en, this message translates to:
  /// **'Boys'**
  String get audienceBoys;

  /// No description provided for @audienceGirls.
  ///
  /// In en, this message translates to:
  /// **'Girls'**
  String get audienceGirls;

  /// No description provided for @audienceMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get audienceMen;

  /// No description provided for @audienceUnisex.
  ///
  /// In en, this message translates to:
  /// **'Unisex'**
  String get audienceUnisex;

  /// No description provided for @audienceWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get audienceWomen;

  /// No description provided for @bioHint.
  ///
  /// In en, this message translates to:
  /// **'What do you like to wear and swap?'**
  String get bioHint;

  /// No description provided for @bioLabel.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get bioLabel;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @chooseCityInstead.
  ///
  /// In en, this message translates to:
  /// **'Choose my city instead'**
  String get chooseCityInstead;

  /// No description provided for @chooseCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your city'**
  String get chooseCityTitle;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @chooseLanguageBody.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time in Settings.'**
  String get chooseLanguageBody;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguageTitle;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @completeProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell other members what to call you.'**
  String get completeProfileSubtitle;

  /// No description provided for @completeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get completeProfileTitle;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get confirmLocation;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get continueWithEmail;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Continue with phone'**
  String get continueWithPhone;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @defaultPlace.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultPlace;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountAction;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account removes your profile, sizes and saved places and signs you out on every device. This cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'I understand this cannot be undone'**
  String get deleteAccountConfirm;

  /// No description provided for @deletePlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{label}\"?'**
  String deletePlaceTitle(String label);

  /// No description provided for @documentVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String documentVersion(int version);

  /// No description provided for @downloadData.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get downloadData;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editPlace.
  ///
  /// In en, this message translates to:
  /// **'Edit place'**
  String get editPlace;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @exportPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your data… tap to check'**
  String get exportPreparing;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get fieldRequired;

  /// No description provided for @findingPlace.
  ///
  /// In en, this message translates to:
  /// **'Finding this place…'**
  String get findingPlace;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will email you a 6-digit code.'**
  String get forgotSubtitle;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotTitle;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @guestBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to list items, make offers and chat safely with other members.'**
  String get guestBody;

  /// No description provided for @guestTitle.
  ///
  /// In en, this message translates to:
  /// **'Join FitWear'**
  String get guestTitle;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @legalNoteAnd.
  ///
  /// In en, this message translates to:
  /// **' and the '**
  String get legalNoteAnd;

  /// No description provided for @legalNotePrefix.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the '**
  String get legalNotePrefix;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access is off. You can still move the map yourself.'**
  String get locationDenied;

  /// No description provided for @locationExplainBody.
  ///
  /// In en, this message translates to:
  /// **'We use your location to show clothes near you and sort by distance. Other members never see your exact location.'**
  String get locationExplainBody;

  /// No description provided for @locationExplainTitle.
  ///
  /// In en, this message translates to:
  /// **'Find clothes near you'**
  String get locationExplainTitle;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this phone.'**
  String get locationServiceOff;

  /// No description provided for @makeDefault.
  ///
  /// In en, this message translates to:
  /// **'Make default'**
  String get makeDefault;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @moreSection.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreSection;

  /// No description provided for @mySizes.
  ///
  /// In en, this message translates to:
  /// **'My sizes'**
  String get mySizes;

  /// No description provided for @mySizesHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap the sizes you wear. Your feed and filters will show these first.'**
  String get mySizesHelp;

  /// No description provided for @mySizesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used to show items that fit you'**
  String get mySizesSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 2 characters.'**
  String get nameTooShort;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @noCitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No cities match your search.'**
  String get noCitiesFound;

  /// No description provided for @noPlacesBody.
  ///
  /// In en, this message translates to:
  /// **'Save Home or Work to list items and meet up faster.'**
  String get noPlacesBody;

  /// No description provided for @noPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'No places found.'**
  String get noPlacesFound;

  /// No description provided for @noPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet'**
  String get noPlacesTitle;

  /// No description provided for @notAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get notAdded;

  /// No description provided for @onboardingExchangeBody.
  ///
  /// In en, this message translates to:
  /// **'Swap for something you love, sell for cash, or give it away.'**
  String get onboardingExchangeBody;

  /// No description provided for @onboardingExchangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange, sell or give away'**
  String get onboardingExchangeTitle;

  /// No description provided for @onboardingListBody.
  ///
  /// In en, this message translates to:
  /// **'Clothes and shoes that no longer fit can find a new home in minutes.'**
  String get onboardingListBody;

  /// No description provided for @onboardingListTitle.
  ///
  /// In en, this message translates to:
  /// **'Give your clothes a second life'**
  String get onboardingListTitle;

  /// No description provided for @onboardingSafeBody.
  ///
  /// In en, this message translates to:
  /// **'Verified members, ratings and protected in-app payments.'**
  String get onboardingSafeBody;

  /// No description provided for @onboardingSafeTitle.
  ///
  /// In en, this message translates to:
  /// **'Deal safely'**
  String get onboardingSafeTitle;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @openSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// No description provided for @otpFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get otpFieldLabel;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent to {phone}'**
  String otpSubtitle(String phone);

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get otpTitle;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordRules.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters with letters and numbers.'**
  String get passwordRules;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'01X XXXX XXXX'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number.'**
  String get phoneInvalid;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @phoneSmsNote.
  ///
  /// In en, this message translates to:
  /// **'We will send you a one-time code by SMS. Standard rates may apply.'**
  String get phoneSmsNote;

  /// No description provided for @phoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will text you a code to sign in or create your account.'**
  String get phoneSubtitle;

  /// No description provided for @phoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your phone number'**
  String get phoneTitle;

  /// No description provided for @phoneVerifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Phone verified'**
  String get phoneVerifiedBadge;

  /// No description provided for @phoneVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is verified.'**
  String get phoneVerifiedMessage;

  /// No description provided for @pickLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get pickLocationTitle;

  /// No description provided for @pickOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pick on the map'**
  String get pickOnMap;

  /// No description provided for @pickOnMapRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the location on the map.'**
  String get pickOnMapRequired;

  /// No description provided for @placeHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get placeHome;

  /// No description provided for @placeName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get placeName;

  /// No description provided for @placePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only you see this exact point. Other members see the area name only.'**
  String get placePrivacyNote;

  /// No description provided for @placeWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get placeWork;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get profileSaved;

  /// No description provided for @prohibitedItems.
  ///
  /// In en, this message translates to:
  /// **'Prohibited items'**
  String get prohibitedItems;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @requestDataCopy.
  ///
  /// In en, this message translates to:
  /// **'Get a copy of my data'**
  String get requestDataCopy;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendIn(int seconds);

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get resetPassword;

  /// No description provided for @resetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we emailed to {email} and choose a new password.'**
  String resetSubtitle(String email);

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get resetTitle;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @savedPlaces.
  ///
  /// In en, this message translates to:
  /// **'Saved places'**
  String get savedPlaces;

  /// No description provided for @searchCities.
  ///
  /// In en, this message translates to:
  /// **'Search cities'**
  String get searchCities;

  /// No description provided for @searchPlaces.
  ///
  /// In en, this message translates to:
  /// **'Search for a place'**
  String get searchPlaces;

  /// No description provided for @selectedPoint.
  ///
  /// In en, this message translates to:
  /// **'Selected point'**
  String get selectedPoint;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInOrJoin.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create account'**
  String get signInOrJoin;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange and sell clothes with people near you.'**
  String get signInSubtitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to FitWear'**
  String get signInTitle;

  /// No description provided for @signInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get signInWithEmail;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of FitWear?'**
  String get signOutConfirmTitle;

  /// No description provided for @sizesSaved.
  ///
  /// In en, this message translates to:
  /// **'Your sizes are saved.'**
  String get sizesSaved;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @unnamedMember.
  ///
  /// In en, this message translates to:
  /// **'FitWear member'**
  String get unnamedMember;

  /// No description provided for @useAnotherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get useAnotherEmail;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @verifyPhoneAction.
  ///
  /// In en, this message translates to:
  /// **'Verify phone'**
  String get verifyPhoneAction;

  /// No description provided for @verifyPhoneCalloutBody.
  ///
  /// In en, this message translates to:
  /// **'A verified phone is needed to list items, chat and make offers.'**
  String get verifyPhoneCalloutBody;

  /// No description provided for @verifyPhoneCalloutTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get verifyPhoneCalloutTitle;

  /// No description provided for @verifyPhoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will text a code to confirm this number is yours.'**
  String get verifyPhoneSubtitle;

  /// No description provided for @verifyPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get verifyPhoneTitle;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @addItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get addItemTitle;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @allowCashMeetup.
  ///
  /// In en, this message translates to:
  /// **'Accept cash on meet-up'**
  String get allowCashMeetup;

  /// No description provided for @allowCashMeetupHelp.
  ///
  /// In en, this message translates to:
  /// **'Cash payments are not protected by FitWear.'**
  String get allowCashMeetupHelp;

  /// No description provided for @approximateArea.
  ///
  /// In en, this message translates to:
  /// **'Approximate area. The exact place is shared only after a deal is agreed.'**
  String get approximateArea;

  /// No description provided for @askForIt.
  ///
  /// In en, this message translates to:
  /// **'Ask for it'**
  String get askForIt;

  /// No description provided for @audienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get audienceTitle;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @brandHint.
  ///
  /// In en, this message translates to:
  /// **'Search brands (optional)'**
  String get brandHint;

  /// No description provided for @brandSelected.
  ///
  /// In en, this message translates to:
  /// **'Brand selected from the list.'**
  String get brandSelected;

  /// No description provided for @brandTitle.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brandTitle;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buyNow;

  /// No description provided for @categoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryTitle;

  /// No description provided for @centimetres.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get centimetres;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get changesSaved;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose category and type'**
  String get chooseCategory;

  /// No description provided for @chooseCategoryFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose the category first, then the size.'**
  String get chooseCategoryFirst;

  /// No description provided for @chooseUpTo.
  ///
  /// In en, this message translates to:
  /// **'Choose up to {count}'**
  String chooseUpTo(int count);

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get clothes;

  /// No description provided for @cmValue.
  ///
  /// In en, this message translates to:
  /// **'{value} cm'**
  String cmValue(String value);

  /// No description provided for @colourTitle.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colourTitle;

  /// No description provided for @completedDeals.
  ///
  /// In en, this message translates to:
  /// **'Completed deals'**
  String get completedDeals;

  /// No description provided for @conditionFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get conditionFair;

  /// No description provided for @conditionFairHelp.
  ///
  /// In en, this message translates to:
  /// **'Visible wear or small flaws, all described in the photos.'**
  String get conditionFairHelp;

  /// No description provided for @conditionGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get conditionGood;

  /// No description provided for @conditionGoodHelp.
  ///
  /// In en, this message translates to:
  /// **'Worn, with light signs of use. No holes or stains.'**
  String get conditionGoodHelp;

  /// No description provided for @conditionLikeNew.
  ///
  /// In en, this message translates to:
  /// **'Like new'**
  String get conditionLikeNew;

  /// No description provided for @conditionLikeNewHelp.
  ///
  /// In en, this message translates to:
  /// **'Worn once or twice, no signs of wear.'**
  String get conditionLikeNewHelp;

  /// No description provided for @conditionNewWithTags.
  ///
  /// In en, this message translates to:
  /// **'New with tags'**
  String get conditionNewWithTags;

  /// No description provided for @conditionNewWithTagsHelp.
  ///
  /// In en, this message translates to:
  /// **'Never worn, original tags still attached.'**
  String get conditionNewWithTagsHelp;

  /// No description provided for @conditionNewWithoutTags.
  ///
  /// In en, this message translates to:
  /// **'New without tags'**
  String get conditionNewWithoutTags;

  /// No description provided for @conditionNewWithoutTagsHelp.
  ///
  /// In en, this message translates to:
  /// **'Never worn, tags removed.'**
  String get conditionNewWithoutTagsHelp;

  /// No description provided for @conditionTitle.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get conditionTitle;

  /// No description provided for @continueEditing.
  ///
  /// In en, this message translates to:
  /// **'Continue editing'**
  String get continueEditing;

  /// No description provided for @coverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get coverPhoto;

  /// No description provided for @dealExchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get dealExchange;

  /// No description provided for @dealExchangeHelp.
  ///
  /// In en, this message translates to:
  /// **'Swap it for something you want.'**
  String get dealExchangeHelp;

  /// No description provided for @dealExchangeOrSell.
  ///
  /// In en, this message translates to:
  /// **'Exchange or sell'**
  String get dealExchangeOrSell;

  /// No description provided for @dealExchangeOrSellHelp.
  ///
  /// In en, this message translates to:
  /// **'Open to both: set a price and accept swaps.'**
  String get dealExchangeOrSellHelp;

  /// No description provided for @dealGiveAway.
  ///
  /// In en, this message translates to:
  /// **'Give away'**
  String get dealGiveAway;

  /// No description provided for @dealGiveAwayHelp.
  ///
  /// In en, this message translates to:
  /// **'Free, for someone who will wear it.'**
  String get dealGiveAwayHelp;

  /// No description provided for @dealSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get dealSell;

  /// No description provided for @dealSellHelp.
  ///
  /// In en, this message translates to:
  /// **'Fixed price, optionally negotiable.'**
  String get dealSellHelp;

  /// No description provided for @dealTitle.
  ///
  /// In en, this message translates to:
  /// **'Deal'**
  String get dealTitle;

  /// No description provided for @dealsComingBody.
  ///
  /// In en, this message translates to:
  /// **'Offers, exchanges and in-app payments open in the next update. You can already save and share items you like.'**
  String get dealsComingBody;

  /// No description provided for @dealsComingTitle.
  ///
  /// In en, this message translates to:
  /// **'Deals are almost here'**
  String get dealsComingTitle;

  /// No description provided for @deleteListingBody.
  ///
  /// In en, this message translates to:
  /// **'The listing and its photos will be removed. This cannot be undone.'**
  String get deleteListingBody;

  /// No description provided for @deleteListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this listing?'**
  String get deleteListingTitle;

  /// No description provided for @deliveryMeetup.
  ///
  /// In en, this message translates to:
  /// **'Meet in person'**
  String get deliveryMeetup;

  /// No description provided for @deliveryMeetupHelp.
  ///
  /// In en, this message translates to:
  /// **'Meet in a public place nearby.'**
  String get deliveryMeetupHelp;

  /// No description provided for @deliveryShipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get deliveryShipping;

  /// No description provided for @deliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'How can it be handed over?'**
  String get deliveryTitle;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @discardDraft.
  ///
  /// In en, this message translates to:
  /// **'Discard draft'**
  String get discardDraft;

  /// No description provided for @discardDraftBody.
  ///
  /// In en, this message translates to:
  /// **'The draft and its photos will be deleted.'**
  String get discardDraftBody;

  /// No description provided for @discardDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this draft?'**
  String get discardDraftTitle;

  /// No description provided for @draftBanner.
  ///
  /// In en, this message translates to:
  /// **'This is a draft. Only you can see it.'**
  String get draftBanner;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItem;

  /// No description provided for @euSize.
  ///
  /// In en, this message translates to:
  /// **'EU'**
  String get euSize;

  /// No description provided for @feeBreakdown.
  ///
  /// In en, this message translates to:
  /// **'FitWear fee {fee} + VAT {vat}, paid only when it sells.'**
  String feeBreakdown(String fee, String vat);

  /// No description provided for @finishBeforePublishing.
  ///
  /// In en, this message translates to:
  /// **'Finish the highlighted sections to publish.'**
  String get finishBeforePublishing;

  /// No description provided for @hiddenBanner.
  ///
  /// In en, this message translates to:
  /// **'This listing was hidden by our team. Check your notifications.'**
  String get hiddenBanner;

  /// No description provided for @itemDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Fit, flaws, why you are letting it go…'**
  String get itemDescriptionHint;

  /// No description provided for @itemDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get itemDescriptionLabel;

  /// No description provided for @itemLocationPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Others only see the area name and an approximate point.'**
  String get itemLocationPrivacy;

  /// No description provided for @itemLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Where is it?'**
  String get itemLocationTitle;

  /// No description provided for @itemPublished.
  ///
  /// In en, this message translates to:
  /// **'Your item is live.'**
  String get itemPublished;

  /// No description provided for @itemTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Blue denim jacket'**
  String get itemTitleHint;

  /// No description provided for @itemTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get itemTitleLabel;

  /// No description provided for @length.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get length;

  /// No description provided for @letterSize.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get letterSize;

  /// No description provided for @listingAudienceMismatch.
  ///
  /// In en, this message translates to:
  /// **'This type is not available for the chosen audience.'**
  String get listingAudienceMismatch;

  /// No description provided for @listingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Listing deleted.'**
  String get listingDeleted;

  /// No description provided for @listingPhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo.'**
  String get listingPhotoRequired;

  /// No description provided for @listingPhotosUploading.
  ///
  /// In en, this message translates to:
  /// **'Wait for the photos to finish uploading.'**
  String get listingPhotosUploading;

  /// No description provided for @listingTitleLength.
  ///
  /// In en, this message translates to:
  /// **'Use 5 to 80 characters.'**
  String get listingTitleLength;

  /// No description provided for @liveListings.
  ///
  /// In en, this message translates to:
  /// **'Live listings'**
  String get liveListings;

  /// No description provided for @localBrand.
  ///
  /// In en, this message translates to:
  /// **'Local brand'**
  String get localBrand;

  /// No description provided for @lookingForHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. size M jacket, sneakers size 42'**
  String get lookingForHint;

  /// No description provided for @lookingForLabel.
  ///
  /// In en, this message translates to:
  /// **'What would you like in return?'**
  String get lookingForLabel;

  /// No description provided for @lookingForTitle.
  ///
  /// In en, this message translates to:
  /// **'Looking for'**
  String get lookingForTitle;

  /// No description provided for @makeOffer.
  ///
  /// In en, this message translates to:
  /// **'Make an offer'**
  String get makeOffer;

  /// No description provided for @materialTitle.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get materialTitle;

  /// No description provided for @measureChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get measureChest;

  /// No description provided for @measureFootLength.
  ///
  /// In en, this message translates to:
  /// **'Foot length'**
  String get measureFootLength;

  /// No description provided for @measureInseam.
  ///
  /// In en, this message translates to:
  /// **'Inseam'**
  String get measureInseam;

  /// No description provided for @measureLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get measureLength;

  /// No description provided for @measureSleeve.
  ///
  /// In en, this message translates to:
  /// **'Sleeve'**
  String get measureSleeve;

  /// No description provided for @measureWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get measureWaist;

  /// No description provided for @measurementsHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Helps buyers check the fit.'**
  String get measurementsHint;

  /// No description provided for @measurementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get measurementsTitle;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get memberSince;

  /// No description provided for @memberSinceYear.
  ///
  /// In en, this message translates to:
  /// **'Member since {year}'**
  String memberSinceYear(int year);

  /// No description provided for @myListings.
  ///
  /// In en, this message translates to:
  /// **'My listings'**
  String get myListings;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @negotiable.
  ///
  /// In en, this message translates to:
  /// **'Price negotiable'**
  String get negotiable;

  /// No description provided for @noClosedListings.
  ///
  /// In en, this message translates to:
  /// **'No finished deals yet'**
  String get noClosedListings;

  /// No description provided for @noDrafts.
  ///
  /// In en, this message translates to:
  /// **'No drafts'**
  String get noDrafts;

  /// No description provided for @noLiveListings.
  ///
  /// In en, this message translates to:
  /// **'Nothing listed yet'**
  String get noLiveListings;

  /// No description provided for @noLiveListingsBody.
  ///
  /// In en, this message translates to:
  /// **'Clothes you no longer wear can find a new home today.'**
  String get noLiveListingsBody;

  /// No description provided for @noPausedListings.
  ///
  /// In en, this message translates to:
  /// **'No paused listings'**
  String get noPausedListings;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingsYet;

  /// No description provided for @noSizeNeeded.
  ///
  /// In en, this message translates to:
  /// **'This type has no size. You can continue.'**
  String get noSizeNeeded;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @openToOffers.
  ///
  /// In en, this message translates to:
  /// **'Open to offers'**
  String get openToOffers;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @otherMaterialLabel.
  ///
  /// In en, this message translates to:
  /// **'Other material'**
  String get otherMaterialLabel;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @pausedBanner.
  ///
  /// In en, this message translates to:
  /// **'Paused. Hidden from search until you resume it.'**
  String get pausedBanner;

  /// No description provided for @pendingReviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Being checked by our team. It will go live shortly.'**
  String get pendingReviewBanner;

  /// No description provided for @photoCount.
  ///
  /// In en, this message translates to:
  /// **'{count} photos'**
  String photoCount(int count);

  /// No description provided for @photoPosition.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String photoPosition(int current, int total);

  /// No description provided for @photoTips.
  ///
  /// In en, this message translates to:
  /// **'Tip: daylight, a plain background, and close-ups of labels and any flaws help it go faster.'**
  String get photoTips;

  /// No description provided for @photosHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {max}. Long-press and drag to reorder; the first is the cover.'**
  String photosHint(int max);

  /// No description provided for @photosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photosTitle;

  /// No description provided for @priceFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get priceFree;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price ({currency})'**
  String priceLabel(String currency);

  /// No description provided for @priceOrExchange.
  ///
  /// In en, this message translates to:
  /// **'{amount} · or exchange'**
  String priceOrExchange(String amount);

  /// No description provided for @proposeExchange.
  ///
  /// In en, this message translates to:
  /// **'Propose exchange'**
  String get proposeExchange;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @ratingSummary.
  ///
  /// In en, this message translates to:
  /// **'★ {rating} ({count})'**
  String ratingSummary(String rating, int count);

  /// No description provided for @ratingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ratings'**
  String ratingsCount(int count);

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @sellerNoItems.
  ///
  /// In en, this message translates to:
  /// **'No live listings right now'**
  String get sellerNoItems;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shippingBuyerPays.
  ///
  /// In en, this message translates to:
  /// **'Buyer pays'**
  String get shippingBuyerPays;

  /// No description provided for @shippingPaidByTitle.
  ///
  /// In en, this message translates to:
  /// **'Who pays for shipping?'**
  String get shippingPaidByTitle;

  /// No description provided for @shippingSellerPays.
  ///
  /// In en, this message translates to:
  /// **'I pay'**
  String get shippingSellerPays;

  /// No description provided for @shoeConversions.
  ///
  /// In en, this message translates to:
  /// **'Approx. UK {uk} · US men {usMen} · US women {usWomen}'**
  String shoeConversions(String uk, String usMen, String usWomen);

  /// No description provided for @shoes.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get shoes;

  /// No description provided for @sizeGuide.
  ///
  /// In en, this message translates to:
  /// **'Size guide'**
  String get sizeGuide;

  /// No description provided for @sizeGuideNote.
  ///
  /// In en, this message translates to:
  /// **'A general guide. Brands differ, so add measurements when you can.'**
  String get sizeGuideNote;

  /// No description provided for @sizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sizeTitle;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get statusActive;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusExchanged.
  ///
  /// In en, this message translates to:
  /// **'Exchanged'**
  String get statusExchanged;

  /// No description provided for @statusGivenAway.
  ///
  /// In en, this message translates to:
  /// **'Given away'**
  String get statusGivenAway;

  /// No description provided for @statusHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get statusHidden;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusPendingReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get statusPendingReview;

  /// No description provided for @statusReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get statusReserved;

  /// No description provided for @statusSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get statusSold;

  /// No description provided for @stepDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get stepDetails;

  /// No description provided for @stepLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get stepLocation;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total} · {name}'**
  String stepOf(int current, int total, String name);

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @styleTitle.
  ///
  /// In en, this message translates to:
  /// **'Season and style'**
  String get styleTitle;

  /// No description provided for @tabClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tabClosed;

  /// No description provided for @tabDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get tabDrafts;

  /// No description provided for @tabLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get tabLive;

  /// No description provided for @tabPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get tabPaused;

  /// No description provided for @untitledItem.
  ///
  /// In en, this message translates to:
  /// **'Untitled item'**
  String get untitledItem;

  /// No description provided for @uploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo'**
  String get uploadingPhoto;

  /// No description provided for @usMen.
  ///
  /// In en, this message translates to:
  /// **'US men'**
  String get usMen;

  /// No description provided for @usWomen.
  ///
  /// In en, this message translates to:
  /// **'US women'**
  String get usWomen;

  /// No description provided for @useBrandAsTyped.
  ///
  /// In en, this message translates to:
  /// **'Use \"{brand}\"'**
  String useBrandAsTyped(String brand);

  /// No description provided for @viewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} views'**
  String viewCount(int count);

  /// No description provided for @waist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get waist;

  /// No description provided for @youWillReceive.
  ///
  /// In en, this message translates to:
  /// **'You will receive {amount}'**
  String youWillReceive(String amount);

  /// No description provided for @feedNearby.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get feedNearby;

  /// No description provided for @feedNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get feedNew;

  /// No description provided for @feedForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get feedForYou;

  /// No description provided for @areaNearYou.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get areaNearYou;

  /// No description provided for @areaNearCity.
  ///
  /// In en, this message translates to:
  /// **'Near {city}'**
  String areaNearCity(String city);

  /// No description provided for @areaEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Everywhere'**
  String get areaEverywhere;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get feedEmptyTitle;

  /// No description provided for @feedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New pieces are added every day. Try a wider area or check back soon.'**
  String get feedEmptyBody;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String distanceKm(String km);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search clothes, brands, types'**
  String get searchHint;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @searchStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your next piece'**
  String get searchStartTitle;

  /// No description provided for @searchStartBody.
  ///
  /// In en, this message translates to:
  /// **'Search by brand, type or what you need.'**
  String get searchStartBody;

  /// No description provided for @browseAll.
  ///
  /// In en, this message translates to:
  /// **'Browse all items'**
  String get browseAll;

  /// No description provided for @suggestionCategory.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get suggestionCategory;

  /// No description provided for @suggestionBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get suggestionBrand;

  /// No description provided for @searchFor.
  ///
  /// In en, this message translates to:
  /// **'Search for \"{query}\"'**
  String searchFor(String query);

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @filtersCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String filtersCount(int count);

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortBy;

  /// No description provided for @sortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get sortNearest;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortPriceAsc.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get sortPriceAsc;

  /// No description provided for @sortPriceDesc.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get sortPriceDesc;

  /// No description provided for @sortPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get sortPopular;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try fewer filters or a different word.'**
  String get noResultsBody;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @saveSearch.
  ///
  /// In en, this message translates to:
  /// **'Save search'**
  String get saveSearch;

  /// No description provided for @saveSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this search'**
  String get saveSearchTitle;

  /// No description provided for @saveSearchName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get saveSearchName;

  /// No description provided for @saveSearchBody.
  ///
  /// In en, this message translates to:
  /// **'We will tell you when new items match.'**
  String get saveSearchBody;

  /// No description provided for @searchSaved.
  ///
  /// In en, this message translates to:
  /// **'Search saved. We will tell you about new matches.'**
  String get searchSaved;

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterCategory;

  /// No description provided for @filterAudience.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get filterAudience;

  /// No description provided for @filterSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get filterSize;

  /// No description provided for @filterMySizes.
  ///
  /// In en, this message translates to:
  /// **'Only my sizes'**
  String get filterMySizes;

  /// No description provided for @filterCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get filterCondition;

  /// No description provided for @filterDeal.
  ///
  /// In en, this message translates to:
  /// **'Deal'**
  String get filterDeal;

  /// No description provided for @filterPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get filterPrice;

  /// No description provided for @filterPriceMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get filterPriceMin;

  /// No description provided for @filterPriceMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get filterPriceMax;

  /// No description provided for @filterColor.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get filterColor;

  /// No description provided for @filterMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get filterMaterial;

  /// No description provided for @filterBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get filterBrand;

  /// No description provided for @filterLocalBrands.
  ///
  /// In en, this message translates to:
  /// **'Local brands only'**
  String get filterLocalBrands;

  /// No description provided for @filterDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get filterDistance;

  /// No description provided for @distanceWithin.
  ///
  /// In en, this message translates to:
  /// **'Within {km} km'**
  String distanceWithin(int km);

  /// No description provided for @filterDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get filterDelivery;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @showResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{Show 1 item} other{Show {count} items}}'**
  String showResultsCount(int count);

  /// No description provided for @showResults.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get showResults;

  /// No description provided for @filtersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Some filters could not load.'**
  String get filtersLoadFailed;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapView;

  /// No description provided for @mapEmptyHere.
  ///
  /// In en, this message translates to:
  /// **'No items in this area. Zoom out or move the map.'**
  String get mapEmptyHere;

  /// No description provided for @mapLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load items here.'**
  String get mapLoadFailed;

  /// No description provided for @mapApproximate.
  ///
  /// In en, this message translates to:
  /// **'Pins show an approximate area, never the exact address.'**
  String get mapApproximate;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Saved items'**
  String get favorites;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved items yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on anything you like to find it here later.'**
  String get favoritesEmptyBody;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get removeFavorite;

  /// No description provided for @savedSearches.
  ///
  /// In en, this message translates to:
  /// **'Saved searches'**
  String get savedSearches;

  /// No description provided for @savedSearchesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved searches'**
  String get savedSearchesEmptyTitle;

  /// No description provided for @savedSearchesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save a search from the results to get alerts for new matches.'**
  String get savedSearchesEmptyBody;

  /// No description provided for @newItemAlerts.
  ///
  /// In en, this message translates to:
  /// **'New-item alerts'**
  String get newItemAlerts;

  /// No description provided for @savedSearchDeleted.
  ///
  /// In en, this message translates to:
  /// **'Search deleted'**
  String get savedSearchDeleted;

  /// No description provided for @similarItems.
  ///
  /// In en, this message translates to:
  /// **'Similar items nearby'**
  String get similarItems;

  /// No description provided for @searchEverything.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get searchEverything;

  /// No description provided for @navInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// No description provided for @inboxMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get inboxMessages;

  /// No description provided for @inboxOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get inboxOffers;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When you message a member or get an offer, it shows here.'**
  String get inboxEmptyBody;

  /// No description provided for @inboxSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your messages and offers.'**
  String get inboxSignIn;

  /// No description provided for @dealsBuying.
  ///
  /// In en, this message translates to:
  /// **'Buying'**
  String get dealsBuying;

  /// No description provided for @dealsSelling.
  ///
  /// In en, this message translates to:
  /// **'Selling'**
  String get dealsSelling;

  /// No description provided for @dealsOpen.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get dealsOpen;

  /// No description provided for @dealsClosed.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get dealsClosed;

  /// No description provided for @dealsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No offers here'**
  String get dealsEmptyTitle;

  /// No description provided for @dealsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Offers you send or receive show here.'**
  String get dealsEmptyBody;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatSendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get chatSendPhoto;

  /// No description provided for @chatTyping.
  ///
  /// In en, this message translates to:
  /// **'typing...'**
  String get chatTyping;

  /// No description provided for @chatSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get chatSeen;

  /// No description provided for @chatContactHidden.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers and links show once a deal is accepted.'**
  String get chatContactHidden;

  /// No description provided for @chatBlocked.
  ///
  /// In en, this message translates to:
  /// **'You can\'t message this member.'**
  String get chatBlocked;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'Say hello and ask anything about the item.'**
  String get chatEmpty;

  /// No description provided for @chatNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get chatNotSent;

  /// No description provided for @chatRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get chatRetry;

  /// No description provided for @chatDiscard.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatDiscard;

  /// No description provided for @chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhoto;

  /// No description provided for @appCredit.
  ///
  /// In en, this message translates to:
  /// **'v1 made by caydro'**
  String get appCredit;

  /// No description provided for @inboxPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a chat'**
  String get inboxPickTitle;

  /// No description provided for @inboxPickBody.
  ///
  /// In en, this message translates to:
  /// **'Your messages open here.'**
  String get inboxPickBody;

  /// No description provided for @meetingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for their answer'**
  String get meetingWaiting;

  /// No description provided for @meetingMeetHere.
  ///
  /// In en, this message translates to:
  /// **'Meet here?'**
  String get meetingMeetHere;

  /// No description provided for @chatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// No description provided for @chatNewMessages.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get chatNewMessages;

  /// No description provided for @chatJumpToLatest.
  ///
  /// In en, this message translates to:
  /// **'Go to the latest message'**
  String get chatJumpToLatest;

  /// No description provided for @chatCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get chatCopied;

  /// No description provided for @chatStartAvailable.
  ///
  /// In en, this message translates to:
  /// **'Is it still available?'**
  String get chatStartAvailable;

  /// No description provided for @chatStartCondition.
  ///
  /// In en, this message translates to:
  /// **'Are there any flaws or stains?'**
  String get chatStartCondition;

  /// No description provided for @chatStartPrice.
  ///
  /// In en, this message translates to:
  /// **'Is the price negotiable?'**
  String get chatStartPrice;

  /// No description provided for @chatStartMeet.
  ///
  /// In en, this message translates to:
  /// **'Where can we meet?'**
  String get chatStartMeet;

  /// No description provided for @meetingPlace.
  ///
  /// In en, this message translates to:
  /// **'Meeting place'**
  String get meetingPlace;

  /// No description provided for @meetingSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest a meeting place'**
  String get meetingSuggest;

  /// No description provided for @meetingPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to meet?'**
  String get meetingPickTitle;

  /// No description provided for @meetingSuggestHere.
  ///
  /// In en, this message translates to:
  /// **'Suggest this place'**
  String get meetingSuggestHere;

  /// No description provided for @meetingSafety.
  ///
  /// In en, this message translates to:
  /// **'Choose a busy public place. Everything you pick here is shown to the other member.'**
  String get meetingSafety;

  /// No description provided for @meetingPinned.
  ///
  /// In en, this message translates to:
  /// **'Meeting place agreed'**
  String get meetingPinned;

  /// No description provided for @meetingPointOnMap.
  ///
  /// In en, this message translates to:
  /// **'Point on the map'**
  String get meetingPointOnMap;

  /// No description provided for @meetingAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get meetingAccept;

  /// No description provided for @meetingDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get meetingDecline;

  /// No description provided for @meetingWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get meetingWithdraw;

  /// No description provided for @meetingChange.
  ///
  /// In en, this message translates to:
  /// **'Suggest another place'**
  String get meetingChange;

  /// No description provided for @meetingRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get meetingRemove;

  /// No description provided for @meetingDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get meetingDirections;

  /// No description provided for @meetingYouSuggested.
  ///
  /// In en, this message translates to:
  /// **'You suggested a meeting place'**
  String get meetingYouSuggested;

  /// No description provided for @meetingYouAccepted.
  ///
  /// In en, this message translates to:
  /// **'You agreed on the meeting place'**
  String get meetingYouAccepted;

  /// No description provided for @meetingYouDeclined.
  ///
  /// In en, this message translates to:
  /// **'You declined the meeting place'**
  String get meetingYouDeclined;

  /// No description provided for @meetingYouWithdrew.
  ///
  /// In en, this message translates to:
  /// **'You withdrew your suggestion'**
  String get meetingYouWithdrew;

  /// No description provided for @meetingYouRemoved.
  ///
  /// In en, this message translates to:
  /// **'You removed the meeting place'**
  String get meetingYouRemoved;

  /// No description provided for @meetingTheySuggested.
  ///
  /// In en, this message translates to:
  /// **'{name} suggested a meeting place'**
  String meetingTheySuggested(String name);

  /// No description provided for @meetingTheyAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} agreed on the meeting place'**
  String meetingTheyAccepted(String name);

  /// No description provided for @meetingTheyDeclined.
  ///
  /// In en, this message translates to:
  /// **'{name} declined the meeting place'**
  String meetingTheyDeclined(String name);

  /// No description provided for @meetingTheyWithdrew.
  ///
  /// In en, this message translates to:
  /// **'{name} withdrew the suggestion'**
  String meetingTheyWithdrew(String name);

  /// No description provided for @meetingTheyRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed the meeting place'**
  String meetingTheyRemoved(String name);

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @blockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockTitle(String name);

  /// No description provided for @blockBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see each other\'s items or messages.'**
  String get blockBody;

  /// No description provided for @viewItem.
  ///
  /// In en, this message translates to:
  /// **'View item'**
  String get viewItem;

  /// No description provided for @viewDeal.
  ///
  /// In en, this message translates to:
  /// **'View deal'**
  String get viewDeal;

  /// No description provided for @messageMember.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageMember;

  /// No description provided for @dealKindPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get dealKindPurchase;

  /// No description provided for @dealKindOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get dealKindOffer;

  /// No description provided for @dealKindExchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get dealKindExchange;

  /// No description provided for @dealKindRequest.
  ///
  /// In en, this message translates to:
  /// **'Free item request'**
  String get dealKindRequest;

  /// No description provided for @dealStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer'**
  String get dealStatusPending;

  /// No description provided for @dealStatusCountered.
  ///
  /// In en, this message translates to:
  /// **'Counter-offer'**
  String get dealStatusCountered;

  /// No description provided for @dealStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get dealStatusAccepted;

  /// No description provided for @dealStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Handover arranged'**
  String get dealStatusScheduled;

  /// No description provided for @dealStatusShipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get dealStatusShipped;

  /// No description provided for @dealStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get dealStatusCompleted;

  /// No description provided for @dealStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get dealStatusDeclined;

  /// No description provided for @dealStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get dealStatusExpired;

  /// No description provided for @dealStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get dealStatusCancelled;

  /// No description provided for @cardOpenedPurchase.
  ///
  /// In en, this message translates to:
  /// **'Wants to buy for {amount}'**
  String cardOpenedPurchase(String amount);

  /// No description provided for @cardOpenedOffer.
  ///
  /// In en, this message translates to:
  /// **'Offered {amount}'**
  String cardOpenedOffer(String amount);

  /// No description provided for @cardOpenedExchange.
  ///
  /// In en, this message translates to:
  /// **'Proposed an exchange: {count, plural, =1{1 item} other{{count} items}}'**
  String cardOpenedExchange(int count);

  /// No description provided for @cardOpenedRequest.
  ///
  /// In en, this message translates to:
  /// **'Asked for this item'**
  String get cardOpenedRequest;

  /// No description provided for @cardCounteredAmount.
  ///
  /// In en, this message translates to:
  /// **'Counter-offer: {amount}'**
  String cardCounteredAmount(String amount);

  /// No description provided for @cardCounteredExchange.
  ///
  /// In en, this message translates to:
  /// **'Changed the exchange'**
  String get cardCounteredExchange;

  /// No description provided for @cardAccepted.
  ///
  /// In en, this message translates to:
  /// **'Deal accepted'**
  String get cardAccepted;

  /// No description provided for @cardDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get cardDeclined;

  /// No description provided for @cardCancelled.
  ///
  /// In en, this message translates to:
  /// **'Deal cancelled'**
  String get cardCancelled;

  /// No description provided for @cardScheduled.
  ///
  /// In en, this message translates to:
  /// **'Handover arranged'**
  String get cardScheduled;

  /// No description provided for @cardShipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get cardShipped;

  /// No description provided for @cardReceived.
  ///
  /// In en, this message translates to:
  /// **'Confirmed receiving the item'**
  String get cardReceived;

  /// No description provided for @cardCompleted.
  ///
  /// In en, this message translates to:
  /// **'Deal completed'**
  String get cardCompleted;

  /// No description provided for @cardExpired.
  ///
  /// In en, this message translates to:
  /// **'Offer expired'**
  String get cardExpired;

  /// No description provided for @cardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The item went to another deal'**
  String get cardUnavailable;

  /// No description provided for @topUpByBuyer.
  ///
  /// In en, this message translates to:
  /// **'+ {amount} top-up from the buyer'**
  String topUpByBuyer(String amount);

  /// No description provided for @topUpBySeller.
  ///
  /// In en, this message translates to:
  /// **'+ {amount} top-up from the seller'**
  String topUpBySeller(String amount);

  /// No description provided for @dealYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn to answer'**
  String get dealYourTurn;

  /// No description provided for @dealWaitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}'**
  String dealWaitingFor(String name);

  /// No description provided for @dealAnswerBy.
  ///
  /// In en, this message translates to:
  /// **'Answer by {date}'**
  String dealAnswerBy(String date);

  /// No description provided for @dealTheirItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get dealTheirItem;

  /// No description provided for @dealOfferedItems.
  ///
  /// In en, this message translates to:
  /// **'Offered in exchange'**
  String get dealOfferedItems;

  /// No description provided for @dealTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get dealTerms;

  /// No description provided for @dealPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get dealPrice;

  /// No description provided for @dealMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get dealMessage;

  /// No description provided for @dealTimeline.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get dealTimeline;

  /// No description provided for @dealHandover.
  ///
  /// In en, this message translates to:
  /// **'Handover'**
  String get dealHandover;

  /// No description provided for @dealPayCash.
  ///
  /// In en, this message translates to:
  /// **'Cash at the meet-up'**
  String get dealPayCash;

  /// No description provided for @dealPayInApp.
  ///
  /// In en, this message translates to:
  /// **'Pay in the app (protected)'**
  String get dealPayInApp;

  /// No description provided for @dealPayInAppSoon.
  ///
  /// In en, this message translates to:
  /// **'Paying in the app opens soon.'**
  String get dealPayInAppSoon;

  /// No description provided for @dealCashNotProtected.
  ///
  /// In en, this message translates to:
  /// **'Cash is not covered by buyer protection.'**
  String get dealCashNotProtected;

  /// No description provided for @actionAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get actionAccept;

  /// No description provided for @actionDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get actionDecline;

  /// No description provided for @actionCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get actionCounter;

  /// No description provided for @actionCancelDeal.
  ///
  /// In en, this message translates to:
  /// **'Cancel deal'**
  String get actionCancelDeal;

  /// No description provided for @actionWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw offer'**
  String get actionWithdraw;

  /// No description provided for @actionArrange.
  ///
  /// In en, this message translates to:
  /// **'Arrange handover'**
  String get actionArrange;

  /// No description provided for @actionChangeArrangement.
  ///
  /// In en, this message translates to:
  /// **'Change handover'**
  String get actionChangeArrangement;

  /// No description provided for @actionMarkShipped.
  ///
  /// In en, this message translates to:
  /// **'Mark as shipped'**
  String get actionMarkShipped;

  /// No description provided for @actionConfirmReceived.
  ///
  /// In en, this message translates to:
  /// **'I received the item'**
  String get actionConfirmReceived;

  /// No description provided for @actionReview.
  ///
  /// In en, this message translates to:
  /// **'Rate this deal'**
  String get actionReview;

  /// No description provided for @actionChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get actionChat;

  /// No description provided for @declineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline this offer?'**
  String get declineTitle;

  /// No description provided for @cancelDealTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this deal?'**
  String get cancelDealTitle;

  /// No description provided for @cancelDealBody.
  ///
  /// In en, this message translates to:
  /// **'Any reserved items go back on sale.'**
  String get cancelDealBody;

  /// No description provided for @cancelReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get cancelReasonHint;

  /// No description provided for @receivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Received the item?'**
  String get receivedTitle;

  /// No description provided for @receivedBody.
  ///
  /// In en, this message translates to:
  /// **'Only confirm after checking it. This completes your side of the deal.'**
  String get receivedBody;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @arrangeTitle.
  ///
  /// In en, this message translates to:
  /// **'How will it change hands?'**
  String get arrangeTitle;

  /// No description provided for @arrangePayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get arrangePayment;

  /// No description provided for @arrangeNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Place and time, e.g. Saturday 5 pm, mall gate 5'**
  String get arrangeNoteHint;

  /// No description provided for @shippingBuyerPaysShort.
  ///
  /// In en, this message translates to:
  /// **'Buyer pays shipping'**
  String get shippingBuyerPaysShort;

  /// No description provided for @shippingSellerPaysShort.
  ///
  /// In en, this message translates to:
  /// **'Seller pays shipping'**
  String get shippingSellerPaysShort;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get reviewTitle;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'A short note (optional)'**
  String get reviewHint;

  /// No description provided for @reviewSend.
  ///
  /// In en, this message translates to:
  /// **'Send review'**
  String get reviewSend;

  /// No description provided for @ratingStars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String ratingStars(int count);

  /// No description provided for @doneAccepted.
  ///
  /// In en, this message translates to:
  /// **'Deal accepted. The items are reserved.'**
  String get doneAccepted;

  /// No description provided for @doneDeclined.
  ///
  /// In en, this message translates to:
  /// **'Offer declined.'**
  String get doneDeclined;

  /// No description provided for @doneCancelled.
  ///
  /// In en, this message translates to:
  /// **'Deal cancelled.'**
  String get doneCancelled;

  /// No description provided for @doneScheduled.
  ///
  /// In en, this message translates to:
  /// **'Handover arranged.'**
  String get doneScheduled;

  /// No description provided for @doneShipped.
  ///
  /// In en, this message translates to:
  /// **'Marked as shipped.'**
  String get doneShipped;

  /// No description provided for @doneReceived.
  ///
  /// In en, this message translates to:
  /// **'Thanks for confirming.'**
  String get doneReceived;

  /// No description provided for @doneReviewed.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your review.'**
  String get doneReviewed;

  /// No description provided for @safetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay safe at the meet-up'**
  String get safetyTitle;

  /// No description provided for @safetyPublic.
  ///
  /// In en, this message translates to:
  /// **'Meet in a busy public place, in daylight if you can.'**
  String get safetyPublic;

  /// No description provided for @safetyCheck.
  ///
  /// In en, this message translates to:
  /// **'Check the item before you confirm or pay.'**
  String get safetyCheck;

  /// No description provided for @safetyInApp.
  ///
  /// In en, this message translates to:
  /// **'Keep chats and payments in FitWear.'**
  String get safetyInApp;

  /// No description provided for @safetyOk.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get safetyOk;

  /// No description provided for @composerPurchase.
  ///
  /// In en, this message translates to:
  /// **'Buy this item'**
  String get composerPurchase;

  /// No description provided for @composerOffer.
  ///
  /// In en, this message translates to:
  /// **'Make an offer'**
  String get composerOffer;

  /// No description provided for @composerExchange.
  ///
  /// In en, this message translates to:
  /// **'Propose an exchange'**
  String get composerExchange;

  /// No description provided for @composerRequest.
  ///
  /// In en, this message translates to:
  /// **'Ask for this item'**
  String get composerRequest;

  /// No description provided for @composerCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter-offer'**
  String get composerCounter;

  /// No description provided for @composerYourOffer.
  ///
  /// In en, this message translates to:
  /// **'Your offer'**
  String get composerYourOffer;

  /// No description provided for @composerListedAt.
  ///
  /// In en, this message translates to:
  /// **'Listed at {price}'**
  String composerListedAt(String price);

  /// No description provided for @composerPurchaseNote.
  ///
  /// In en, this message translates to:
  /// **'The seller confirms, then you arrange the handover together.'**
  String get composerPurchaseNote;

  /// No description provided for @composerRequestNote.
  ///
  /// In en, this message translates to:
  /// **'Tell the owner why you\'d like it. They choose who gets it.'**
  String get composerRequestNote;

  /// No description provided for @composerPickItems.
  ///
  /// In en, this message translates to:
  /// **'Choose up to {max} of your items'**
  String composerPickItems(int max);

  /// No description provided for @composerNoItems.
  ///
  /// In en, this message translates to:
  /// **'You have no live items to offer yet.'**
  String get composerNoItems;

  /// No description provided for @composerListItem.
  ///
  /// In en, this message translates to:
  /// **'List an item'**
  String get composerListItem;

  /// No description provided for @composerTopUp.
  ///
  /// In en, this message translates to:
  /// **'Cash top-up (optional)'**
  String get composerTopUp;

  /// No description provided for @composerWhoAdds.
  ///
  /// In en, this message translates to:
  /// **'Who adds the top-up?'**
  String get composerWhoAdds;

  /// No description provided for @composerIAdd.
  ///
  /// In en, this message translates to:
  /// **'I add it'**
  String get composerIAdd;

  /// No description provided for @composerTheyAdd.
  ///
  /// In en, this message translates to:
  /// **'They add it'**
  String get composerTheyAdd;

  /// No description provided for @composerMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a message (optional)'**
  String get composerMessage;

  /// No description provided for @composerSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get composerSend;

  /// No description provided for @composerAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get composerAmountMissing;

  /// No description provided for @composerAmountTooHigh.
  ///
  /// In en, this message translates to:
  /// **'An offer can\'t be above the price.'**
  String get composerAmountTooHigh;

  /// No description provided for @composerItemsMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one of your items.'**
  String get composerItemsMissing;

  /// No description provided for @composerPayerMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose who adds the top-up.'**
  String get composerPayerMissing;

  /// No description provided for @composerSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. We\'ll tell you when they answer.'**
  String get composerSent;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Offers, replies and saved-search matches show here.'**
  String get notificationsEmptyBody;

  /// No description provided for @notifOfferReceived.
  ///
  /// In en, this message translates to:
  /// **'{name} sent an offer for {item}'**
  String notifOfferReceived(String name, String item);

  /// No description provided for @notifCountered.
  ///
  /// In en, this message translates to:
  /// **'{name} replied to the offer for {item}'**
  String notifCountered(String name, String item);

  /// No description provided for @notifAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted the deal for {item}'**
  String notifAccepted(String name, String item);

  /// No description provided for @notifDeclined.
  ///
  /// In en, this message translates to:
  /// **'{name} declined the deal for {item}'**
  String notifDeclined(String name, String item);

  /// No description provided for @notifCancelled.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled the deal for {item}'**
  String notifCancelled(String name, String item);

  /// No description provided for @notifScheduled.
  ///
  /// In en, this message translates to:
  /// **'{name} arranged the handover of {item}'**
  String notifScheduled(String name, String item);

  /// No description provided for @notifShipped.
  ///
  /// In en, this message translates to:
  /// **'{item} is on its way'**
  String notifShipped(String item);

  /// No description provided for @notifReceived.
  ///
  /// In en, this message translates to:
  /// **'{name} confirmed receiving their item'**
  String notifReceived(String name);

  /// No description provided for @notifCompleted.
  ///
  /// In en, this message translates to:
  /// **'Deal for {item} completed. Rate it now.'**
  String notifCompleted(String item);

  /// No description provided for @notifExpired.
  ///
  /// In en, this message translates to:
  /// **'The offer for {item} expired'**
  String notifExpired(String item);

  /// No description provided for @notifUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{item} went to another deal'**
  String notifUnavailable(String item);

  /// No description provided for @notifSavedSearch.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new item matches} other{{count} new items match}} \"{name}\"'**
  String notifSavedSearch(int count, String name);

  /// No description provided for @someone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get someone;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @reviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get reviewsEmpty;

  /// No description provided for @seeReviews.
  ///
  /// In en, this message translates to:
  /// **'See reviews'**
  String get seeReviews;

  /// No description provided for @dealStatusAwaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get dealStatusAwaitingPayment;

  /// No description provided for @dealStatusDisputed.
  ///
  /// In en, this message translates to:
  /// **'In dispute'**
  String get dealStatusDisputed;

  /// No description provided for @cardPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid. The money is held by FitWear'**
  String get cardPaid;

  /// No description provided for @cardDisputed.
  ///
  /// In en, this message translates to:
  /// **'A dispute was opened'**
  String get cardDisputed;

  /// No description provided for @cardDisputeWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'The dispute was withdrawn'**
  String get cardDisputeWithdrawn;

  /// No description provided for @cardDisputeResolved.
  ///
  /// In en, this message translates to:
  /// **'The dispute was decided'**
  String get cardDisputeResolved;

  /// No description provided for @actionPay.
  ///
  /// In en, this message translates to:
  /// **'Pay securely'**
  String get actionPay;

  /// No description provided for @actionPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} securely'**
  String actionPayAmount(String amount);

  /// No description provided for @actionDispute.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get actionDispute;

  /// No description provided for @actionWithdrawDispute.
  ///
  /// In en, this message translates to:
  /// **'Withdraw dispute'**
  String get actionWithdrawDispute;

  /// No description provided for @withdrawDisputeTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw your dispute?'**
  String get withdrawDisputeTitle;

  /// No description provided for @doneDisputed.
  ///
  /// In en, this message translates to:
  /// **'Dispute opened. The money stays held until our team decides.'**
  String get doneDisputed;

  /// No description provided for @doneDisputeWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Dispute withdrawn.'**
  String get doneDisputeWithdrawn;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentTitle;

  /// No description provided for @paymentProtection.
  ///
  /// In en, this message translates to:
  /// **'Buyer protection'**
  String get paymentProtection;

  /// No description provided for @paymentTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get paymentTotal;

  /// No description provided for @paymentRefundedAmount.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get paymentRefundedAmount;

  /// No description provided for @paymentHeldPayer.
  ///
  /// In en, this message translates to:
  /// **'Paid. FitWear holds the money until you confirm you received the item.'**
  String get paymentHeldPayer;

  /// No description provided for @paymentHeldPayee.
  ///
  /// In en, this message translates to:
  /// **'Paid. You get the money once the buyer confirms.'**
  String get paymentHeldPayee;

  /// No description provided for @paymentReleased.
  ///
  /// In en, this message translates to:
  /// **'The money was paid to the seller\'s wallet.'**
  String get paymentReleased;

  /// No description provided for @paymentRefunded.
  ///
  /// In en, this message translates to:
  /// **'The payment was refunded.'**
  String get paymentRefunded;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the payment to go through.'**
  String get paymentPending;

  /// No description provided for @disputeTitle.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get disputeTitle;

  /// No description provided for @disputeNote.
  ///
  /// In en, this message translates to:
  /// **'The money stays held while our team reviews the chat and photos.'**
  String get disputeNote;

  /// No description provided for @disputeNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Not received'**
  String get disputeNotReceived;

  /// No description provided for @disputeNotAsDescribed.
  ///
  /// In en, this message translates to:
  /// **'Not as described'**
  String get disputeNotAsDescribed;

  /// No description provided for @disputeWrongSize.
  ///
  /// In en, this message translates to:
  /// **'Wrong size'**
  String get disputeWrongSize;

  /// No description provided for @disputeCounterfeit.
  ///
  /// In en, this message translates to:
  /// **'Counterfeit'**
  String get disputeCounterfeit;

  /// No description provided for @disputeOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get disputeOther;

  /// No description provided for @disputeDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get disputeDetailsHint;

  /// No description provided for @disputeSend.
  ///
  /// In en, this message translates to:
  /// **'Open dispute'**
  String get disputeSend;

  /// No description provided for @disputeUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Our team is reviewing this.'**
  String get disputeUnderReview;

  /// No description provided for @notifPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment for {item} is held safely'**
  String notifPaid(String item);

  /// No description provided for @notifDisputed.
  ///
  /// In en, this message translates to:
  /// **'{name} opened a dispute on {item}'**
  String notifDisputed(String name, String item);

  /// No description provided for @notifDisputeWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'{name} withdrew the dispute on {item}'**
  String notifDisputeWithdrawn(String name, String item);

  /// No description provided for @notifDisputeResolved.
  ///
  /// In en, this message translates to:
  /// **'The dispute on {item} was decided'**
  String notifDisputeResolved(String item);

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletTitle;

  /// No description provided for @walletAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get walletAvailable;

  /// No description provided for @walletPending.
  ///
  /// In en, this message translates to:
  /// **'{amount} held until buyers confirm'**
  String walletPending(String amount);

  /// No description provided for @walletWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get walletWithdraw;

  /// No description provided for @walletMinimum.
  ///
  /// In en, this message translates to:
  /// **'You can withdraw from {amount}.'**
  String walletMinimum(String amount);

  /// No description provided for @walletPayouts.
  ///
  /// In en, this message translates to:
  /// **'Payouts'**
  String get walletPayouts;

  /// No description provided for @walletHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get walletHistory;

  /// No description provided for @walletHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No movements yet.'**
  String get walletHistoryEmpty;

  /// No description provided for @walletMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get walletMore;

  /// No description provided for @walletEntrySale.
  ///
  /// In en, this message translates to:
  /// **'Sale paid'**
  String get walletEntrySale;

  /// No description provided for @walletEntryPayout.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get walletEntryPayout;

  /// No description provided for @walletEntryPayoutReturned.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal returned'**
  String get walletEntryPayoutReturned;

  /// No description provided for @walletEntryOther.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get walletEntryOther;

  /// No description provided for @walletAvailableAmount.
  ///
  /// In en, this message translates to:
  /// **'Available: {amount}'**
  String walletAvailableAmount(String amount);

  /// No description provided for @payoutRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get payoutRequested;

  /// No description provided for @payoutApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get payoutApproved;

  /// No description provided for @payoutPaid.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get payoutPaid;

  /// No description provided for @payoutRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get payoutRejected;

  /// No description provided for @payoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get payoutFailed;

  /// No description provided for @payoutAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get payoutAmount;

  /// No description provided for @payoutAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get payoutAll;

  /// No description provided for @payoutAmountError.
  ///
  /// In en, this message translates to:
  /// **'From {minimum}, up to your available balance.'**
  String payoutAmountError(String minimum);

  /// No description provided for @payoutYouReceive.
  ///
  /// In en, this message translates to:
  /// **'You receive {net} after a {fee} fee.'**
  String payoutYouReceive(String net, String fee);

  /// No description provided for @payoutMobileWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallet'**
  String get payoutMobileWallet;

  /// No description provided for @payoutBank.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get payoutBank;

  /// No description provided for @payoutAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account holder name'**
  String get payoutAccountName;

  /// No description provided for @payoutWalletPhone.
  ///
  /// In en, this message translates to:
  /// **'Wallet number'**
  String get payoutWalletPhone;

  /// No description provided for @payoutBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get payoutBankName;

  /// No description provided for @payoutIban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get payoutIban;

  /// No description provided for @payoutRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get payoutRequired;

  /// No description provided for @payoutPhoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter an Egyptian mobile number.'**
  String get payoutPhoneError;

  /// No description provided for @payoutIbanError.
  ///
  /// In en, this message translates to:
  /// **'An Egyptian IBAN starts with EG and has 29 characters.'**
  String get payoutIbanError;

  /// No description provided for @payoutReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Your first payouts are checked by our team before they are sent.'**
  String get payoutReviewNote;

  /// No description provided for @payoutSent.
  ///
  /// In en, this message translates to:
  /// **'Payout requested. We\'ll tell you when it is sent.'**
  String get payoutSent;

  /// No description provided for @invoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipts and invoices'**
  String get invoicesTitle;

  /// No description provided for @invoicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet'**
  String get invoicesEmpty;

  /// No description provided for @invoiceReceipt.
  ///
  /// In en, this message translates to:
  /// **'Payment receipt'**
  String get invoiceReceipt;

  /// No description provided for @invoiceCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission invoice'**
  String get invoiceCommission;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get reportTitle;

  /// No description provided for @reportFakeItem.
  ///
  /// In en, this message translates to:
  /// **'Fake or counterfeit'**
  String get reportFakeItem;

  /// No description provided for @reportWrongDetails.
  ///
  /// In en, this message translates to:
  /// **'Wrong size or condition'**
  String get reportWrongDetails;

  /// No description provided for @reportScam.
  ///
  /// In en, this message translates to:
  /// **'Scam'**
  String get reportScam;

  /// No description provided for @reportOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive'**
  String get reportOffensive;

  /// No description provided for @reportProhibited.
  ///
  /// In en, this message translates to:
  /// **'Prohibited item'**
  String get reportProhibited;

  /// No description provided for @reportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportSpam;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Anything that helps our team (optional)'**
  String get reportDetailsHint;

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSend;

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for telling us. Our team will look at it.'**
  String get reportThanks;

  /// No description provided for @blockedMembers.
  ///
  /// In en, this message translates to:
  /// **'Blocked members'**
  String get blockedMembers;

  /// No description provided for @blockedEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone'**
  String get blockedEmpty;

  /// No description provided for @moderationPending.
  ///
  /// In en, this message translates to:
  /// **'Our team is checking this listing. It goes live once approved.'**
  String get moderationPending;

  /// No description provided for @moderationHidden.
  ///
  /// In en, this message translates to:
  /// **'This listing is hidden by our team.'**
  String get moderationHidden;

  /// No description provided for @moderationHiddenReported.
  ///
  /// In en, this message translates to:
  /// **'Several members reported this listing. It\'s hidden while our team checks it.'**
  String get moderationHiddenReported;

  /// No description provided for @moderationHiddenReason.
  ///
  /// In en, this message translates to:
  /// **'Hidden by our team: {reason}'**
  String moderationHiddenReason(String reason);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
