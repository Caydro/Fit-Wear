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

  @override
  String get addItemTitle => 'Add an item';

  @override
  String get addPhotos => 'Add photos';

  @override
  String get allowCashMeetup => 'Accept cash on meet-up';

  @override
  String get allowCashMeetupHelp => 'Cash payments are not protected by FitWear.';

  @override
  String get approximateArea =>
      'Approximate area. The exact place is shared only after a deal is agreed.';

  @override
  String get askForIt => 'Ask for it';

  @override
  String get audienceTitle => 'Who is it for?';

  @override
  String get back => 'Back';

  @override
  String get brandHint => 'Search brands (optional)';

  @override
  String get brandSelected => 'Brand selected from the list.';

  @override
  String get brandTitle => 'Brand';

  @override
  String get buyNow => 'Buy';

  @override
  String get categoryTitle => 'Category';

  @override
  String get centimetres => 'cm';

  @override
  String get changesSaved => 'Changes saved.';

  @override
  String get chooseCategory => 'Choose category and type';

  @override
  String get chooseCategoryFirst => 'Choose the category first, then the size.';

  @override
  String chooseUpTo(int count) {
    return 'Choose up to $count';
  }

  @override
  String get clear => 'Clear';

  @override
  String get clothes => 'Clothes';

  @override
  String cmValue(String value) {
    return '$value cm';
  }

  @override
  String get colourTitle => 'Colour';

  @override
  String get completedDeals => 'Completed deals';

  @override
  String get conditionFair => 'Fair';

  @override
  String get conditionFairHelp => 'Visible wear or small flaws, all described in the photos.';

  @override
  String get conditionGood => 'Good';

  @override
  String get conditionGoodHelp => 'Worn, with light signs of use. No holes or stains.';

  @override
  String get conditionLikeNew => 'Like new';

  @override
  String get conditionLikeNewHelp => 'Worn once or twice, no signs of wear.';

  @override
  String get conditionNewWithTags => 'New with tags';

  @override
  String get conditionNewWithTagsHelp => 'Never worn, original tags still attached.';

  @override
  String get conditionNewWithoutTags => 'New without tags';

  @override
  String get conditionNewWithoutTagsHelp => 'Never worn, tags removed.';

  @override
  String get conditionTitle => 'Condition';

  @override
  String get continueEditing => 'Continue editing';

  @override
  String get coverPhoto => 'Cover';

  @override
  String get dealExchange => 'Exchange';

  @override
  String get dealExchangeHelp => 'Swap it for something you want.';

  @override
  String get dealExchangeOrSell => 'Exchange or sell';

  @override
  String get dealExchangeOrSellHelp => 'Open to both: set a price and accept swaps.';

  @override
  String get dealGiveAway => 'Give away';

  @override
  String get dealGiveAwayHelp => 'Free, for someone who will wear it.';

  @override
  String get dealSell => 'Sell';

  @override
  String get dealSellHelp => 'Fixed price, optionally negotiable.';

  @override
  String get dealTitle => 'Deal';

  @override
  String get dealsComingBody =>
      'Offers, exchanges and in-app payments open in the next update. You can already save and share items you like.';

  @override
  String get dealsComingTitle => 'Deals are almost here';

  @override
  String get deleteListingBody =>
      'The listing and its photos will be removed. This cannot be undone.';

  @override
  String get deleteListingTitle => 'Delete this listing?';

  @override
  String get deliveryMeetup => 'Meet in person';

  @override
  String get deliveryMeetupHelp => 'Meet in a public place nearby.';

  @override
  String get deliveryShipping => 'Shipping';

  @override
  String get deliveryTitle => 'How can it be handed over?';

  @override
  String get discard => 'Discard';

  @override
  String get discardDraft => 'Discard draft';

  @override
  String get discardDraftBody => 'The draft and its photos will be deleted.';

  @override
  String get discardDraftTitle => 'Discard this draft?';

  @override
  String get draftBanner => 'This is a draft. Only you can see it.';

  @override
  String get editItem => 'Edit item';

  @override
  String get euSize => 'EU';

  @override
  String feeBreakdown(String fee, String vat) {
    return 'FitWear fee $fee + VAT $vat, paid only when it sells.';
  }

  @override
  String get finishBeforePublishing => 'Finish the highlighted sections to publish.';

  @override
  String get hiddenBanner => 'This listing was hidden by our team. Check your notifications.';

  @override
  String get itemDescriptionHint => 'Fit, flaws, why you are letting it go…';

  @override
  String get itemDescriptionLabel => 'Description (optional)';

  @override
  String get itemLocationPrivacy => 'Others only see the area name and an approximate point.';

  @override
  String get itemLocationTitle => 'Where is it?';

  @override
  String get itemPublished => 'Your item is live.';

  @override
  String get itemTitleHint => 'e.g. Blue denim jacket';

  @override
  String get itemTitleLabel => 'Title';

  @override
  String get length => 'Length';

  @override
  String get letterSize => 'Letter';

  @override
  String get listingAudienceMismatch => 'This type is not available for the chosen audience.';

  @override
  String get listingDeleted => 'Listing deleted.';

  @override
  String get listingPhotoRequired => 'Add at least one photo.';

  @override
  String get listingPhotosUploading => 'Wait for the photos to finish uploading.';

  @override
  String get listingTitleLength => 'Use 5 to 80 characters.';

  @override
  String get liveListings => 'Live listings';

  @override
  String get localBrand => 'Local brand';

  @override
  String get lookingForHint => 'e.g. size M jacket, sneakers size 42';

  @override
  String get lookingForLabel => 'What would you like in return?';

  @override
  String get lookingForTitle => 'Looking for';

  @override
  String get makeOffer => 'Make an offer';

  @override
  String get materialTitle => 'Material';

  @override
  String get measureChest => 'Chest';

  @override
  String get measureFootLength => 'Foot length';

  @override
  String get measureInseam => 'Inseam';

  @override
  String get measureLength => 'Length';

  @override
  String get measureSleeve => 'Sleeve';

  @override
  String get measureWaist => 'Waist';

  @override
  String get measurementsHint => 'Optional. Helps buyers check the fit.';

  @override
  String get measurementsTitle => 'Measurements';

  @override
  String get memberSince => 'Member since';

  @override
  String memberSinceYear(int year) {
    return 'Member since $year';
  }

  @override
  String get myListings => 'My listings';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get negotiable => 'Price negotiable';

  @override
  String get noClosedListings => 'No finished deals yet';

  @override
  String get noDrafts => 'No drafts';

  @override
  String get noLiveListings => 'Nothing listed yet';

  @override
  String get noLiveListingsBody => 'Clothes you no longer wear can find a new home today.';

  @override
  String get noPausedListings => 'No paused listings';

  @override
  String get noRatingsYet => 'No ratings yet';

  @override
  String get noSizeNeeded => 'This type has no size. You can continue.';

  @override
  String get notSet => 'Not set';

  @override
  String get openToOffers => 'Open to offers';

  @override
  String get optional => 'Optional';

  @override
  String get otherMaterialLabel => 'Other material';

  @override
  String get pause => 'Pause';

  @override
  String get pausedBanner => 'Paused. Hidden from search until you resume it.';

  @override
  String get pendingReviewBanner => 'Being checked by our team. It will go live shortly.';

  @override
  String photoCount(int count) {
    return '$count photos';
  }

  @override
  String photoPosition(int current, int total) {
    return '$current of $total';
  }

  @override
  String get photoTips =>
      'Tip: daylight, a plain background, and close-ups of labels and any flaws help it go faster.';

  @override
  String photosHint(int max) {
    return 'Up to $max. Long-press and drag to reorder; the first is the cover.';
  }

  @override
  String get photosTitle => 'Photos';

  @override
  String get priceFree => 'Free';

  @override
  String priceLabel(String currency) {
    return 'Price ($currency)';
  }

  @override
  String priceOrExchange(String amount) {
    return '$amount · or exchange';
  }

  @override
  String get proposeExchange => 'Propose exchange';

  @override
  String get publish => 'Publish';

  @override
  String ratingSummary(String rating, int count) {
    return '★ $rating ($count)';
  }

  @override
  String ratingsCount(int count) {
    return '$count ratings';
  }

  @override
  String get resume => 'Resume';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get sellerNoItems => 'No live listings right now';

  @override
  String get share => 'Share';

  @override
  String get shippingBuyerPays => 'Buyer pays';

  @override
  String get shippingPaidByTitle => 'Who pays for shipping?';

  @override
  String get shippingSellerPays => 'I pay';

  @override
  String shoeConversions(String uk, String usMen, String usWomen) {
    return 'Approx. UK $uk · US men $usMen · US women $usWomen';
  }

  @override
  String get shoes => 'Shoes';

  @override
  String get sizeGuide => 'Size guide';

  @override
  String get sizeGuideNote => 'A general guide. Brands differ, so add measurements when you can.';

  @override
  String get sizeTitle => 'Size';

  @override
  String get statusActive => 'Live';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusExchanged => 'Exchanged';

  @override
  String get statusGivenAway => 'Given away';

  @override
  String get statusHidden => 'Hidden';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusPendingReview => 'In review';

  @override
  String get statusReserved => 'Reserved';

  @override
  String get statusSold => 'Sold';

  @override
  String get stepDetails => 'Details';

  @override
  String get stepLocation => 'Location';

  @override
  String stepOf(int current, int total, String name) {
    return 'Step $current of $total · $name';
  }

  @override
  String get stepReview => 'Review';

  @override
  String get styleTitle => 'Season and style';

  @override
  String get tabClosed => 'Closed';

  @override
  String get tabDrafts => 'Drafts';

  @override
  String get tabLive => 'Live';

  @override
  String get tabPaused => 'Paused';

  @override
  String get untitledItem => 'Untitled item';

  @override
  String get uploadingPhoto => 'Uploading photo';

  @override
  String get usMen => 'US men';

  @override
  String get usWomen => 'US women';

  @override
  String useBrandAsTyped(String brand) {
    return 'Use \"$brand\"';
  }

  @override
  String viewCount(int count) {
    return '$count views';
  }

  @override
  String get waist => 'Waist';

  @override
  String youWillReceive(String amount) {
    return 'You will receive $amount';
  }

  @override
  String get feedNearby => 'Nearby';

  @override
  String get feedNew => 'New';

  @override
  String get feedForYou => 'For you';

  @override
  String get areaNearYou => 'Near you';

  @override
  String areaNearCity(String city) {
    return 'Near $city';
  }

  @override
  String get areaEverywhere => 'Everywhere';

  @override
  String get feedEmptyTitle => 'Nothing here yet';

  @override
  String get feedEmptyBody =>
      'New pieces are added every day. Try a wider area or check back soon.';

  @override
  String distanceKm(String km) {
    return '$km km away';
  }

  @override
  String get searchHint => 'Search clothes, brands, types';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get clearAll => 'Clear all';

  @override
  String get remove => 'Remove';

  @override
  String get searchStartTitle => 'Find your next piece';

  @override
  String get searchStartBody => 'Search by brand, type or what you need.';

  @override
  String get browseAll => 'Browse all items';

  @override
  String get suggestionCategory => 'Type';

  @override
  String get suggestionBrand => 'Brand';

  @override
  String searchFor(String query) {
    return 'Search for \"$query\"';
  }

  @override
  String get filters => 'Filters';

  @override
  String filtersCount(int count) {
    return 'Filters ($count)';
  }

  @override
  String get sortBy => 'Sort';

  @override
  String get sortNearest => 'Nearest';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortPriceAsc => 'Price: low to high';

  @override
  String get sortPriceDesc => 'Price: high to low';

  @override
  String get sortPopular => 'Most popular';

  @override
  String get noResultsTitle => 'No matches';

  @override
  String get noResultsBody => 'Try fewer filters or a different word.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get saveSearch => 'Save search';

  @override
  String get saveSearchTitle => 'Save this search';

  @override
  String get saveSearchName => 'Name';

  @override
  String get saveSearchBody => 'We will tell you when new items match.';

  @override
  String get searchSaved => 'Search saved. We will tell you about new matches.';

  @override
  String get filterCategory => 'Type';

  @override
  String get filterAudience => 'For';

  @override
  String get filterSize => 'Size';

  @override
  String get filterMySizes => 'Only my sizes';

  @override
  String get filterCondition => 'Condition';

  @override
  String get filterDeal => 'Deal';

  @override
  String get filterPrice => 'Price';

  @override
  String get filterPriceMin => 'Min';

  @override
  String get filterPriceMax => 'Max';

  @override
  String get filterColor => 'Colour';

  @override
  String get filterMaterial => 'Material';

  @override
  String get filterBrand => 'Brand';

  @override
  String get filterLocalBrands => 'Local brands only';

  @override
  String get filterDistance => 'Distance';

  @override
  String distanceWithin(int km) {
    return 'Within $km km';
  }

  @override
  String get filterDelivery => 'Delivery';

  @override
  String get reset => 'Reset';

  @override
  String showResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count items',
      one: 'Show 1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get showResults => 'Show results';

  @override
  String get filtersLoadFailed => 'Some filters could not load.';

  @override
  String get mapView => 'Map';

  @override
  String get mapEmptyHere => 'No items in this area. Zoom out or move the map.';

  @override
  String get mapLoadFailed => 'Could not load items here.';

  @override
  String get mapApproximate => 'Pins show an approximate area, never the exact address.';

  @override
  String get favorites => 'Saved items';

  @override
  String get favoritesEmptyTitle => 'No saved items yet';

  @override
  String get favoritesEmptyBody => 'Tap the heart on anything you like to find it here later.';

  @override
  String get addFavorite => 'Save';

  @override
  String get removeFavorite => 'Remove from saved';

  @override
  String get savedSearches => 'Saved searches';

  @override
  String get savedSearchesEmptyTitle => 'No saved searches';

  @override
  String get savedSearchesEmptyBody =>
      'Save a search from the results to get alerts for new matches.';

  @override
  String get newItemAlerts => 'New-item alerts';

  @override
  String get savedSearchDeleted => 'Search deleted';

  @override
  String get similarItems => 'Similar items nearby';

  @override
  String get searchEverything => 'Everything';

  @override
  String get navInbox => 'Inbox';

  @override
  String get inboxMessages => 'Messages';

  @override
  String get inboxOffers => 'Offers';

  @override
  String get inboxEmptyTitle => 'No messages yet';

  @override
  String get inboxEmptyBody => 'When you message a member or get an offer, it shows here.';

  @override
  String get inboxSignIn => 'Sign in to see your messages and offers.';

  @override
  String get dealsBuying => 'Buying';

  @override
  String get dealsSelling => 'Selling';

  @override
  String get dealsOpen => 'Active';

  @override
  String get dealsClosed => 'Finished';

  @override
  String get dealsEmptyTitle => 'No offers here';

  @override
  String get dealsEmptyBody => 'Offers you send or receive show here.';

  @override
  String get chatHint => 'Message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatSendPhoto => 'Send a photo';

  @override
  String get chatTyping => 'typing...';

  @override
  String get chatSeen => 'Seen';

  @override
  String get chatContactHidden => 'Phone numbers and links show once a deal is accepted.';

  @override
  String get chatBlocked => 'You can\'t message this member.';

  @override
  String get chatEmpty => 'Say hello and ask anything about the item.';

  @override
  String get chatNotSent => 'Not sent';

  @override
  String get chatRetry => 'Retry';

  @override
  String get chatDiscard => 'Delete';

  @override
  String get chatPhoto => 'Photo';

  @override
  String get appCredit => 'v1 made by caydro';

  @override
  String get inboxPickTitle => 'Pick a chat';

  @override
  String get inboxPickBody => 'Your messages open here.';

  @override
  String get meetingWaiting => 'Waiting for their answer';

  @override
  String get meetingMeetHere => 'Meet here?';

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get chatNewMessages => 'New messages';

  @override
  String get chatJumpToLatest => 'Go to the latest message';

  @override
  String get chatCopied => 'Message copied';

  @override
  String get chatStartAvailable => 'Is it still available?';

  @override
  String get chatStartCondition => 'Are there any flaws or stains?';

  @override
  String get chatStartPrice => 'Is the price negotiable?';

  @override
  String get chatStartMeet => 'Where can we meet?';

  @override
  String get meetingPlace => 'Meeting place';

  @override
  String get meetingSuggest => 'Suggest a meeting place';

  @override
  String get meetingPickTitle => 'Where to meet?';

  @override
  String get meetingSuggestHere => 'Suggest this place';

  @override
  String get meetingSafety =>
      'Choose a busy public place. Everything you pick here is shown to the other member.';

  @override
  String get meetingPinned => 'Meeting place agreed';

  @override
  String get meetingPointOnMap => 'Point on the map';

  @override
  String get meetingAccept => 'Accept';

  @override
  String get meetingDecline => 'Decline';

  @override
  String get meetingWithdraw => 'Withdraw';

  @override
  String get meetingChange => 'Suggest another place';

  @override
  String get meetingRemove => 'Remove';

  @override
  String get meetingDirections => 'Directions';

  @override
  String get meetingYouSuggested => 'You suggested a meeting place';

  @override
  String get meetingYouAccepted => 'You agreed on the meeting place';

  @override
  String get meetingYouDeclined => 'You declined the meeting place';

  @override
  String get meetingYouWithdrew => 'You withdrew your suggestion';

  @override
  String get meetingYouRemoved => 'You removed the meeting place';

  @override
  String meetingTheySuggested(String name) {
    return '$name suggested a meeting place';
  }

  @override
  String meetingTheyAccepted(String name) {
    return '$name agreed on the meeting place';
  }

  @override
  String meetingTheyDeclined(String name) {
    return '$name declined the meeting place';
  }

  @override
  String meetingTheyWithdrew(String name) {
    return '$name withdrew the suggestion';
  }

  @override
  String meetingTheyRemoved(String name) {
    return '$name removed the meeting place';
  }

  @override
  String get block => 'Block';

  @override
  String get unblock => 'Unblock';

  @override
  String blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get blockBody => 'You won\'t see each other\'s items or messages.';

  @override
  String get viewItem => 'View item';

  @override
  String get viewDeal => 'View deal';

  @override
  String get messageMember => 'Message';

  @override
  String get dealKindPurchase => 'Purchase';

  @override
  String get dealKindOffer => 'Offer';

  @override
  String get dealKindExchange => 'Exchange';

  @override
  String get dealKindRequest => 'Free item request';

  @override
  String get dealStatusPending => 'Waiting for an answer';

  @override
  String get dealStatusCountered => 'Counter-offer';

  @override
  String get dealStatusAccepted => 'Accepted';

  @override
  String get dealStatusScheduled => 'Handover arranged';

  @override
  String get dealStatusShipped => 'Shipped';

  @override
  String get dealStatusCompleted => 'Completed';

  @override
  String get dealStatusDeclined => 'Declined';

  @override
  String get dealStatusExpired => 'Expired';

  @override
  String get dealStatusCancelled => 'Cancelled';

  @override
  String cardOpenedPurchase(String amount) {
    return 'Wants to buy for $amount';
  }

  @override
  String cardOpenedOffer(String amount) {
    return 'Offered $amount';
  }

  @override
  String cardOpenedExchange(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Proposed an exchange: $_temp0';
  }

  @override
  String get cardOpenedRequest => 'Asked for this item';

  @override
  String cardCounteredAmount(String amount) {
    return 'Counter-offer: $amount';
  }

  @override
  String get cardCounteredExchange => 'Changed the exchange';

  @override
  String get cardAccepted => 'Deal accepted';

  @override
  String get cardDeclined => 'Declined';

  @override
  String get cardCancelled => 'Deal cancelled';

  @override
  String get cardScheduled => 'Handover arranged';

  @override
  String get cardShipped => 'Shipped';

  @override
  String get cardReceived => 'Confirmed receiving the item';

  @override
  String get cardCompleted => 'Deal completed';

  @override
  String get cardExpired => 'Offer expired';

  @override
  String get cardUnavailable => 'The item went to another deal';

  @override
  String topUpByBuyer(String amount) {
    return '+ $amount top-up from the buyer';
  }

  @override
  String topUpBySeller(String amount) {
    return '+ $amount top-up from the seller';
  }

  @override
  String get dealYourTurn => 'Your turn to answer';

  @override
  String dealWaitingFor(String name) {
    return 'Waiting for $name';
  }

  @override
  String dealAnswerBy(String date) {
    return 'Answer by $date';
  }

  @override
  String get dealTheirItem => 'Item';

  @override
  String get dealOfferedItems => 'Offered in exchange';

  @override
  String get dealTerms => 'Terms';

  @override
  String get dealPrice => 'Price';

  @override
  String get dealMessage => 'Message';

  @override
  String get dealTimeline => 'History';

  @override
  String get dealHandover => 'Handover';

  @override
  String get dealPayCash => 'Cash at the meet-up';

  @override
  String get dealPayInApp => 'Pay in the app (protected)';

  @override
  String get dealPayInAppSoon => 'Paying in the app opens soon.';

  @override
  String get dealCashNotProtected => 'Cash is not covered by buyer protection.';

  @override
  String get actionAccept => 'Accept';

  @override
  String get actionDecline => 'Decline';

  @override
  String get actionCounter => 'Counter';

  @override
  String get actionCancelDeal => 'Cancel deal';

  @override
  String get actionWithdraw => 'Withdraw offer';

  @override
  String get actionArrange => 'Arrange handover';

  @override
  String get actionChangeArrangement => 'Change handover';

  @override
  String get actionMarkShipped => 'Mark as shipped';

  @override
  String get actionConfirmReceived => 'I received the item';

  @override
  String get actionReview => 'Rate this deal';

  @override
  String get actionChat => 'Chat';

  @override
  String get declineTitle => 'Decline this offer?';

  @override
  String get cancelDealTitle => 'Cancel this deal?';

  @override
  String get cancelDealBody => 'Any reserved items go back on sale.';

  @override
  String get cancelReasonHint => 'Reason (optional)';

  @override
  String get receivedTitle => 'Received the item?';

  @override
  String get receivedBody =>
      'Only confirm after checking it. This completes your side of the deal.';

  @override
  String get keep => 'Keep';

  @override
  String get confirm => 'Confirm';

  @override
  String get arrangeTitle => 'How will it change hands?';

  @override
  String get arrangePayment => 'Payment';

  @override
  String get arrangeNoteHint => 'Place and time, e.g. Saturday 5 pm, mall gate 5';

  @override
  String get shippingBuyerPaysShort => 'Buyer pays shipping';

  @override
  String get shippingSellerPaysShort => 'Seller pays shipping';

  @override
  String get reviewTitle => 'How was it?';

  @override
  String get reviewHint => 'A short note (optional)';

  @override
  String get reviewSend => 'Send review';

  @override
  String ratingStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get doneAccepted => 'Deal accepted. The items are reserved.';

  @override
  String get doneDeclined => 'Offer declined.';

  @override
  String get doneCancelled => 'Deal cancelled.';

  @override
  String get doneScheduled => 'Handover arranged.';

  @override
  String get doneShipped => 'Marked as shipped.';

  @override
  String get doneReceived => 'Thanks for confirming.';

  @override
  String get doneReviewed => 'Thanks for your review.';

  @override
  String get safetyTitle => 'Stay safe at the meet-up';

  @override
  String get safetyPublic => 'Meet in a busy public place, in daylight if you can.';

  @override
  String get safetyCheck => 'Check the item before you confirm or pay.';

  @override
  String get safetyInApp => 'Keep chats and payments in FitWear.';

  @override
  String get safetyOk => 'Got it';

  @override
  String get composerPurchase => 'Buy this item';

  @override
  String get composerOffer => 'Make an offer';

  @override
  String get composerExchange => 'Propose an exchange';

  @override
  String get composerRequest => 'Ask for this item';

  @override
  String get composerCounter => 'Counter-offer';

  @override
  String get composerYourOffer => 'Your offer';

  @override
  String composerListedAt(String price) {
    return 'Listed at $price';
  }

  @override
  String get composerPurchaseNote => 'The seller confirms, then you arrange the handover together.';

  @override
  String get composerRequestNote => 'Tell the owner why you\'d like it. They choose who gets it.';

  @override
  String composerPickItems(int max) {
    return 'Choose up to $max of your items';
  }

  @override
  String get composerNoItems => 'You have no live items to offer yet.';

  @override
  String get composerListItem => 'List an item';

  @override
  String get composerTopUp => 'Cash top-up (optional)';

  @override
  String get composerWhoAdds => 'Who adds the top-up?';

  @override
  String get composerIAdd => 'I add it';

  @override
  String get composerTheyAdd => 'They add it';

  @override
  String get composerMessage => 'Add a message (optional)';

  @override
  String get composerSend => 'Send';

  @override
  String get composerAmountMissing => 'Enter an amount.';

  @override
  String get composerAmountTooHigh => 'An offer can\'t be above the price.';

  @override
  String get composerItemsMissing => 'Choose at least one of your items.';

  @override
  String get composerPayerMissing => 'Choose who adds the top-up.';

  @override
  String get composerSent => 'Sent. We\'ll tell you when they answer.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get notificationsEmptyTitle => 'You\'re all caught up';

  @override
  String get notificationsEmptyBody => 'Offers, replies and saved-search matches show here.';

  @override
  String notifOfferReceived(String name, String item) {
    return '$name sent an offer for $item';
  }

  @override
  String notifCountered(String name, String item) {
    return '$name replied to the offer for $item';
  }

  @override
  String notifAccepted(String name, String item) {
    return '$name accepted the deal for $item';
  }

  @override
  String notifDeclined(String name, String item) {
    return '$name declined the deal for $item';
  }

  @override
  String notifCancelled(String name, String item) {
    return '$name cancelled the deal for $item';
  }

  @override
  String notifScheduled(String name, String item) {
    return '$name arranged the handover of $item';
  }

  @override
  String notifShipped(String item) {
    return '$item is on its way';
  }

  @override
  String notifReceived(String name) {
    return '$name confirmed receiving their item';
  }

  @override
  String notifCompleted(String item) {
    return 'Deal for $item completed. Rate it now.';
  }

  @override
  String notifExpired(String item) {
    return 'The offer for $item expired';
  }

  @override
  String notifUnavailable(String item) {
    return '$item went to another deal';
  }

  @override
  String notifSavedSearch(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new items match',
      one: '1 new item matches',
    );
    return '$_temp0 \"$name\"';
  }

  @override
  String get someone => 'Someone';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get reviewsEmpty => 'No reviews yet';

  @override
  String get seeReviews => 'See reviews';

  @override
  String get dealStatusAwaitingPayment => 'Waiting for payment';

  @override
  String get dealStatusDisputed => 'In dispute';

  @override
  String get cardPaid => 'Paid. The money is held by FitWear';

  @override
  String get cardDisputed => 'A dispute was opened';

  @override
  String get cardDisputeWithdrawn => 'The dispute was withdrawn';

  @override
  String get cardDisputeResolved => 'The dispute was decided';

  @override
  String get actionPay => 'Pay securely';

  @override
  String actionPayAmount(String amount) {
    return 'Pay $amount securely';
  }

  @override
  String get actionDispute => 'Report a problem';

  @override
  String get actionWithdrawDispute => 'Withdraw dispute';

  @override
  String get withdrawDisputeTitle => 'Withdraw your dispute?';

  @override
  String get doneDisputed => 'Dispute opened. The money stays held until our team decides.';

  @override
  String get doneDisputeWithdrawn => 'Dispute withdrawn.';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get paymentProtection => 'Buyer protection';

  @override
  String get paymentTotal => 'Total';

  @override
  String get paymentRefundedAmount => 'Refunded';

  @override
  String get paymentHeldPayer =>
      'Paid. FitWear holds the money until you confirm you received the item.';

  @override
  String get paymentHeldPayee => 'Paid. You get the money once the buyer confirms.';

  @override
  String get paymentReleased => 'The money was paid to the seller\'s wallet.';

  @override
  String get paymentRefunded => 'The payment was refunded.';

  @override
  String get paymentPending => 'Waiting for the payment to go through.';

  @override
  String get disputeTitle => 'What went wrong?';

  @override
  String get disputeNote => 'The money stays held while our team reviews the chat and photos.';

  @override
  String get disputeNotReceived => 'Not received';

  @override
  String get disputeNotAsDescribed => 'Not as described';

  @override
  String get disputeWrongSize => 'Wrong size';

  @override
  String get disputeCounterfeit => 'Counterfeit';

  @override
  String get disputeOther => 'Something else';

  @override
  String get disputeDetailsHint => 'What happened?';

  @override
  String get disputeSend => 'Open dispute';

  @override
  String get disputeUnderReview => 'Our team is reviewing this.';

  @override
  String notifPaid(String item) {
    return 'Payment for $item is held safely';
  }

  @override
  String notifDisputed(String name, String item) {
    return '$name opened a dispute on $item';
  }

  @override
  String notifDisputeWithdrawn(String name, String item) {
    return '$name withdrew the dispute on $item';
  }

  @override
  String notifDisputeResolved(String item) {
    return 'The dispute on $item was decided';
  }

  @override
  String get walletTitle => 'Wallet';

  @override
  String get walletAvailable => 'Available';

  @override
  String walletPending(String amount) {
    return '$amount held until buyers confirm';
  }

  @override
  String get walletWithdraw => 'Withdraw';

  @override
  String walletMinimum(String amount) {
    return 'You can withdraw from $amount.';
  }

  @override
  String get walletPayouts => 'Payouts';

  @override
  String get walletHistory => 'History';

  @override
  String get walletHistoryEmpty => 'No movements yet.';

  @override
  String get walletMore => 'Show more';

  @override
  String get walletEntrySale => 'Sale paid';

  @override
  String get walletEntryPayout => 'Withdrawal';

  @override
  String get walletEntryPayoutReturned => 'Withdrawal returned';

  @override
  String get walletEntryOther => 'Adjustment';

  @override
  String walletAvailableAmount(String amount) {
    return 'Available: $amount';
  }

  @override
  String get payoutRequested => 'Requested';

  @override
  String get payoutApproved => 'Approved';

  @override
  String get payoutPaid => 'Sent';

  @override
  String get payoutRejected => 'Rejected';

  @override
  String get payoutFailed => 'Failed';

  @override
  String get payoutAmount => 'Amount';

  @override
  String get payoutAll => 'All';

  @override
  String payoutAmountError(String minimum) {
    return 'From $minimum, up to your available balance.';
  }

  @override
  String payoutYouReceive(String net, String fee) {
    return 'You receive $net after a $fee fee.';
  }

  @override
  String get payoutMobileWallet => 'Mobile wallet';

  @override
  String get payoutBank => 'Bank account';

  @override
  String get payoutAccountName => 'Account holder name';

  @override
  String get payoutWalletPhone => 'Wallet number';

  @override
  String get payoutBankName => 'Bank';

  @override
  String get payoutIban => 'IBAN';

  @override
  String get payoutRequired => 'Required';

  @override
  String get payoutPhoneError => 'Enter an Egyptian mobile number.';

  @override
  String get payoutIbanError => 'An Egyptian IBAN starts with EG and has 29 characters.';

  @override
  String get payoutReviewNote => 'Your first payouts are checked by our team before they are sent.';

  @override
  String get payoutSent => 'Payout requested. We\'ll tell you when it is sent.';

  @override
  String get invoicesTitle => 'Receipts and invoices';

  @override
  String get invoicesEmpty => 'No receipts yet';

  @override
  String get invoiceReceipt => 'Payment receipt';

  @override
  String get invoiceCommission => 'Commission invoice';

  @override
  String get report => 'Report';

  @override
  String get reportTitle => 'What\'s wrong?';

  @override
  String get reportFakeItem => 'Fake or counterfeit';

  @override
  String get reportWrongDetails => 'Wrong size or condition';

  @override
  String get reportScam => 'Scam';

  @override
  String get reportOffensive => 'Offensive';

  @override
  String get reportProhibited => 'Prohibited item';

  @override
  String get reportSpam => 'Spam';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportDetailsHint => 'Anything that helps our team (optional)';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportThanks => 'Thanks for telling us. Our team will look at it.';

  @override
  String get blockedMembers => 'Blocked members';

  @override
  String get blockedEmpty => 'You haven\'t blocked anyone';

  @override
  String get moderationPending => 'Our team is checking this listing. It goes live once approved.';

  @override
  String get moderationHidden => 'This listing is hidden by our team.';

  @override
  String get moderationHiddenReported =>
      'Several members reported this listing. It\'s hidden while our team checks it.';

  @override
  String moderationHiddenReason(String reason) {
    return 'Hidden by our team: $reason';
  }
}
