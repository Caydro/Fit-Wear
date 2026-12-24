import 'dart:async';

import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/config/app_flavor.dart';
import 'package:fit_wear/core/di/injection.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/core/router/app_shell.dart';
import 'package:fit_wear/core/services/app_info_service.dart';
import 'package:fit_wear/core/services/connectivity_service.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/core/services/share_service.dart';
import 'package:fit_wear/core/services/url_opener.dart';
import 'package:fit_wear/core/storage/key_value_store.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/complete_profile_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/email_auth_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/forgot_password_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/otp_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/phone_entry_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/session_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/sign_in_hub_view_model.dart';
import 'package:fit_wear/features/auth/ui/views/complete_profile_view.dart';
import 'package:fit_wear/features/auth/ui/views/email_auth_view.dart';
import 'package:fit_wear/features/auth/ui/views/forgot_password_view.dart';
import 'package:fit_wear/features/auth/ui/views/otp_view.dart';
import 'package:fit_wear/features/auth/ui/views/phone_entry_view.dart';
import 'package:fit_wear/features/auth/ui/views/sign_in_hub_view.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_navigation.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fit_wear/features/chat/domain/repositories/chat_repository.dart';
import 'package:fit_wear/features/chat/ui/view_models/chat_view_model.dart';
import 'package:fit_wear/features/chat/ui/view_models/inbox_view_models.dart';
import 'package:fit_wear/features/chat/ui/views/chat_view.dart';
import 'package:fit_wear/features/chat/ui/views/inbox_view.dart';
import 'package:fit_wear/features/chat/ui/views/meeting_place_view.dart';
import 'package:fit_wear/features/chat/ui/views/notifications_view.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_composer_view_model.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_details_view_model.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_lists_view_models.dart';
import 'package:fit_wear/features/deals/ui/views/deal_composer_view.dart';
import 'package:fit_wear/features/deals/ui/views/deal_details_view.dart';
import 'package:fit_wear/features/dev_tools/ui/views/design_gallery_view.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart';
import 'package:fit_wear/features/discovery/ui/view_models/filter_sheet_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/item_feed_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/map_search_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/saved_searches_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/search_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/similar_items_view_model.dart';
import 'package:fit_wear/features/discovery/ui/views/favorites_view.dart';
import 'package:fit_wear/features/discovery/ui/views/home_view.dart';
import 'package:fit_wear/features/discovery/ui/views/map_search_view.dart';
import 'package:fit_wear/features/discovery/ui/views/saved_searches_view.dart';
import 'package:fit_wear/features/discovery/ui/views/search_view.dart';
import 'package:fit_wear/features/discovery/ui/widgets/favorite_heart_button.dart';
import 'package:fit_wear/features/discovery/ui/widgets/similar_items_section.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:fit_wear/features/listing/ui/view_models/item_details_view_model.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:fit_wear/features/listing/ui/view_models/my_listings_view_model.dart';
import 'package:fit_wear/features/listing/ui/view_models/seller_profile_view_model.dart';
import 'package:fit_wear/features/listing/ui/views/item_details_view.dart';
import 'package:fit_wear/features/listing/ui/views/listing_editor_view.dart';
import 'package:fit_wear/features/listing/ui/views/my_listings_view.dart';
import 'package:fit_wear/features/listing/ui/views/photo_gallery_view.dart';
import 'package:fit_wear/features/listing/ui/views/seller_profile_view.dart';
import 'package:fit_wear/features/location/data/services/device_location_service.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/location/domain/repositories/location_repository.dart';
import 'package:fit_wear/features/location/ui/view_models/location_picker_view_model.dart';
import 'package:fit_wear/features/location/ui/views/location_picker_view.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/app_config_repository.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/city_picker_view_model.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/intro_view_model.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/location_permission_view_model.dart';
import 'package:fit_wear/features/onboarding/ui/views/blocking_notice_view.dart';
import 'package:fit_wear/features/onboarding/ui/views/city_picker_view.dart';
import 'package:fit_wear/features/onboarding/ui/views/intro_view.dart';
import 'package:fit_wear/features/onboarding/ui/views/location_permission_view.dart';
import 'package:fit_wear/features/onboarding/ui/views/onboarding_view.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:fit_wear/features/profile/ui/view_models/address_edit_view_model.dart';
import 'package:fit_wear/features/profile/ui/view_models/addresses_view_model.dart';
import 'package:fit_wear/features/profile/ui/view_models/delete_account_view_model.dart';
import 'package:fit_wear/features/profile/ui/view_models/edit_profile_view_model.dart';
import 'package:fit_wear/features/profile/ui/view_models/legal_view_model.dart';
import 'package:fit_wear/features/profile/ui/view_models/my_sizes_view_model.dart';
import 'package:fit_wear/features/profile/ui/views/address_edit_view.dart';
import 'package:fit_wear/features/profile/ui/views/addresses_view.dart';
import 'package:fit_wear/features/profile/ui/views/delete_account_view.dart';
import 'package:fit_wear/features/profile/ui/views/edit_profile_view.dart';
import 'package:fit_wear/features/profile/ui/views/legal_view.dart';
import 'package:fit_wear/features/profile/ui/views/my_sizes_view.dart';
import 'package:fit_wear/features/profile/ui/views/profile_hub_view.dart';
import 'package:fit_wear/features/safety/safety.dart';
import 'package:fit_wear/features/settings/ui/views/settings_view.dart';
import 'package:fit_wear/features/wallet/data/wallet_repository.dart';
import 'package:fit_wear/features/wallet/domain/wallet_models.dart';
import 'package:fit_wear/features/wallet/ui/wallet_view_models.dart';
import 'package:fit_wear/features/wallet/ui/wallet_views.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

part 'app_router.g.dart';

/// Typed routes (generated by go_router_builder). Navigate with
/// `const HomeRoute().go(context)`, never with raw path strings.
GoRouter createAppRouter(AuthRepository auth) {
  var hasStarted = false;
  return GoRouter(
    routes: $appRoutes,
    initialLocation: const IntroRoute().location,
    refreshListenable: _SessionListenable(auth.userChanges),
    redirect: (context, state) {
      // A link or notification that starts the app still goes through startup first: it restores
      // the session and checks for maintenance and forced updates, then opens the page.
      if (!hasStarted) {
        hasStarted = true;
        if (state.matchedLocation != const IntroRoute().location) {
          return IntroRoute(from: state.uri.toString()).location;
        }
      }
      return authRedirect(state.matchedLocation, auth.currentUser);
    },
  );
}

/// Member-only pages need a session; a member with an unfinished profile must
/// finish it first; signed-in members skip the sign-in screens.
String? authRedirect(String location, AppUser? user) {
  const memberOnly = [
    '/profile/edit',
    '/profile/sizes',
    '/profile/places',
    '/profile/verify-phone',
    '/profile/settings/delete-account',
    '/location-picker',
    '/sell',
    '/profile/listings',
    '/profile/wallet',
    '/profile/invoices',
    '/profile/blocked',
    '/auth/complete-profile',
    '/favorites',
    '/saved-searches',
    '/chats',
    // One deal. The Inbox tab itself (/deals) invites guests to sign in without trapping them.
    '/deals/',
    '/notifications',
  ];
  final needsMember = memberOnly.any(location.startsWith);
  final isSignInFlow =
      location.startsWith('/auth') && !location.startsWith('/auth/complete-profile');

  final isItemEdit = RegExp('^/items/[^/]+/(edit|chat|deal)').hasMatch(location);
  if (user == null) return needsMember || isItemEdit ? const SignInRoute().location : null;
  if (isSignInFlow) {
    return user.isProfileComplete
        ? const ProfileRoute().location
        : const CompleteProfileRoute().location;
  }
  if (needsMember && !user.isProfileComplete && !location.startsWith('/auth/complete-profile')) {
    return const CompleteProfileRoute().location;
  }
  return null;
}

/// Makes the router check its rules again whenever someone signs in or out.
class _SessionListenable extends ChangeNotifier {
  _SessionListenable(Stream<AppUser?> changes) {
    _subscription = changes.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AppUser?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

// ---------------------------------------------------------------- startup

/// The start page: animation while the session and settings load.
@TypedGoRoute<IntroRoute>(path: '/')
class IntroRoute extends GoRouteData with $IntroRoute {
  const IntroRoute({this.from});

  /// The page a link asked for; opened once startup is done.
  final String? from;

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = getIt<IntroViewModel>();
      unawaited(viewModel.start());
      return viewModel;
    },
    child: IntroView(
      onReady: (context) {
        final target = from;
        // Links carry a full address; only the path inside the app matters.
        final uri = target == null ? null : Uri.tryParse(target);
        if (uri == null || !uri.path.startsWith('/')) return const HomeRoute().go(context);
        context.go(Uri(path: uri.path, query: uri.hasQuery ? uri.query : null).toString());
      },
    ),
  );
}

/// The real app stores only. This page can be opened by a link, and a fake "update" button that
/// leads to someone's own download would be a good trick.
bool isStoreLink(Uri uri) =>
    uri.isScheme('https') &&
    const {'play.google.com', 'apps.apple.com', 'itunes.apple.com'}.contains(uri.host);

/// Shown when this app version is too old for the server.
@TypedGoRoute<ForceUpdateRoute>(path: '/update')
class ForceUpdateRoute extends GoRouteData with $ForceUpdateRoute {
  const ForceUpdateRoute({this.storeUrl});

  final String? storeUrl;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final uri = storeUrl == null ? null : Uri.tryParse(storeUrl!);
    return ForceUpdateView(
      onUpdate: uri == null || !isStoreLink(uri)
          ? null
          : () => getIt<UrlOpener>().openExternal(uri),
    );
  }
}

/// Shown while the service is down for maintenance.
@TypedGoRoute<MaintenanceRoute>(path: '/maintenance')
class MaintenanceRoute extends GoRouteData with $MaintenanceRoute {
  const MaintenanceRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      MaintenanceView(onRetry: () => const IntroRoute().go(context));
}

// ---------------------------------------------------------------- onboarding

@TypedGoRoute<OnboardingRoute>(
  path: '/onboarding',
  routes: [
    TypedGoRoute<LocationPermissionRoute>(path: 'location'),
    TypedGoRoute<CityPickerRoute>(path: 'city'),
  ],
)
/// First launch: language, then a short tour.
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  const OnboardingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const OnboardingView();
}

/// First launch: explains why location helps before the phone asks for it.
class LocationPermissionRoute extends GoRouteData with $LocationPermissionRoute {
  const LocationPermissionRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) => getIt<LocationPermissionViewModel>(),
    child: const LocationPermissionView(),
  );
}

/// Choosing a city by hand instead of sharing the location.
class CityPickerRoute extends GoRouteData with $CityPickerRoute {
  const CityPickerRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = getIt<CityPickerViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const CityPickerView(),
  );
}

// ---------------------------------------------------------------- sign-in

@TypedGoRoute<SignInRoute>(
  path: '/auth',
  routes: [
    TypedGoRoute<PhoneEntryRoute>(path: 'phone'),
    TypedGoRoute<OtpRoute>(path: 'code'),
    TypedGoRoute<EmailAuthRoute>(path: 'email'),
    TypedGoRoute<ForgotPasswordRoute>(path: 'forgot'),
    TypedGoRoute<CompleteProfileRoute>(path: 'complete-profile'),
  ],
)
/// Choosing how to sign in.
class SignInRoute extends GoRouteData with $SignInRoute {
  const SignInRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      BlocProvider(create: (_) => getIt<SignInHubViewModel>(), child: const SignInHubView());
}

/// Signing in with a phone number: asks for the number.
class PhoneEntryRoute extends GoRouteData with $PhoneEntryRoute {
  const PhoneEntryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) => PhoneEntryViewModel.signIn(getIt<AuthRepository>()),
    child: PhoneEntryView(
      onCodeSent: (context, phone, resendIn) =>
          OtpRoute(phone: phone, resendIn: resendIn.inSeconds).push<void>(context),
    ),
  );
}

/// Signing in with a phone number: asks for the code from the SMS.
class OtpRoute extends GoRouteData with $OtpRoute {
  const OtpRoute({required this.phone, this.resendIn = 60});

  final String phone;
  final int resendIn;

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) => OtpViewModel.signIn(getIt<AuthRepository>(), phone, Duration(seconds: resendIn)),
    child: const OtpView(onVerified: goAfterSignIn),
  );
}

/// Signing in or registering with email and password.
class EmailAuthRoute extends GoRouteData with $EmailAuthRoute {
  const EmailAuthRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      BlocProvider(create: (_) => getIt<EmailAuthViewModel>(), child: const EmailAuthView());
}

/// Setting a new password with a code sent by email.
class ForgotPasswordRoute extends GoRouteData with $ForgotPasswordRoute {
  const ForgotPasswordRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) => getIt<ForgotPasswordViewModel>(),
    child: const ForgotPasswordView(),
  );
}

/// A new member's name, city and agreement to the terms.
class CompleteProfileRoute extends GoRouteData with $CompleteProfileRoute {
  const CompleteProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final auth = getIt<AuthRepository>();
    return BlocProvider(
      create: (_) {
        final viewModel = getIt<CompleteProfileViewModel>();
        unawaited(viewModel.load(initialName: auth.currentUser?.name));
        return viewModel;
      },
      child: CompleteProfileView(onSignOut: auth.signOut),
    );
  }
}

/// Terms, privacy policy or prohibited items, by [slug].
@TypedGoRoute<LegalRoute>(path: '/legal/:slug')
class LegalRoute extends GoRouteData with $LegalRoute {
  const LegalRoute({required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = LegalViewModel(getIt<ProfileRepository>(), slug);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const LegalView(),
  );
}

/// The member's city, else the default map centre.
GeoPoint _homeCenter() {
  final home = getIt<OnboardingRepository>().homeCity;
  return GeoPoint(
    home?.latitude ?? MapConfig.defaultLatitude,
    home?.longitude ?? MapConfig.defaultLongitude,
  );
}

/// Picking a point on the map; returns a `PickedLocation`.
@TypedGoRoute<LocationPickerRoute>(path: '/location-picker')
class LocationPickerRoute extends GoRouteData with $LocationPickerRoute {
  const LocationPickerRoute({this.lat, this.lng});

  final double? lat;
  final double? lng;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final center = lat != null && lng != null ? GeoPoint(lat!, lng!) : _homeCenter();
    return BlocProvider(
      create: (_) => LocationPickerViewModel(
        getIt<LocationRepository>(),
        getIt<DeviceLocationService>(),
        initialCenter: center,
      ),
      child: const LocationPickerView(),
    );
  }
}

/// Adding a new item.
@TypedGoRoute<SellRoute>(path: '/sell')
class SellRoute extends GoRouteData with $SellRoute {
  const SellRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => _editor(context, null);
}

/// Shared builder for "add item" and "edit item".
Widget _editor(BuildContext context, String? itemId) {
  final currency = getIt<AppConfigRepository>().current?.currencyCode ?? 'EGP';
  return BlocProvider(
    create: (_) {
      final viewModel = ListingEditorViewModel(
        getIt<ListingRepository>(),
        getIt<CatalogRepository>(),
        getIt<ListingDraftStore>(),
      );
      unawaited(viewModel.start(itemId: itemId));
      return viewModel;
    },
    child: ListingEditorView(
      picker: getIt<ImagePickerService>(),
      currency: currency,
      savedPlaces: getIt<ProfileRepository>().addresses().then(
        (result) => result.valueOrNull ?? const <Address>[],
      ),
      pickOnMap: (context, near) => LocationPickerRoute(
        lat: near?.latitude,
        lng: near?.longitude,
      ).push<PickedLocation>(context),
      onPublished: (context, item) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.itemPublished)));
        ItemDetailsRoute(id: item.id).pushReplacement(context);
      },
      onSavedChanges: (context) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.changesSaved)));
        context.pop(true);
      },
      onBlocked: (context, blocker) => switch (blocker) {
        PublishBlocker.phoneUnverified => const VerifyPhoneRoute().push<void>(context),
        PublishBlocker.termsRequired => const CompleteProfileRoute().push<void>(context),
      },
    ),
  );
}

// ---------------------------------------------------------------- items

@TypedGoRoute<ItemDetailsRoute>(
  path: '/items/:id',
  routes: [
    TypedGoRoute<ItemEditRoute>(path: 'edit'),
    TypedGoRoute<ItemPhotosRoute>(path: 'photos'),
    TypedGoRoute<ItemChatRoute>(path: 'chat'),
    TypedGoRoute<DealComposerRoute>(path: 'deal'),
  ],
)
/// One item.
class ItemDetailsRoute extends GoRouteData with $ItemDetailsRoute {
  const ItemDetailsRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    key: ValueKey(id),
    create: (_) {
      final viewModel = ItemDetailsViewModel(getIt<ListingRepository>(), id);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: ItemDetailsView(
      onOpenGallery: (context, photos, index) =>
          ItemPhotosRoute(id: id, index: index, $extra: photos).push<void>(context),
      onOpenSeller: (context, seller) => SellerRoute(id: seller.id).push<void>(context),
      onEdit: (context, item) async {
        final changed = await ItemEditRoute(id: item.id).push<bool>(context);
        if (context.mounted && (changed ?? false)) {
          await context.read<ItemDetailsViewModel>().load();
        }
      },
      onShare: (item) => getIt<ShareService>().shareLink(
        item.title ?? '',
        Uri.parse('${LinkConfig.webBase}/items/${item.id}'),
      ),
      onDealIntent: (context, item, intent) => DealComposerRoute(
        id: item.id,
        kind: switch (intent) {
          DealIntent.buy => DealKind.purchase,
          DealIntent.offer => DealKind.offer,
          DealIntent.exchange => DealKind.exchange,
          DealIntent.request => DealKind.request,
        }.name,
      ).push<void>(context),
      onMessage: (context, item) => ItemChatRoute(id: item.id).push<void>(context),
      onReport: (context, item) => reportFlow(
        context,
        safety: getIt<SafetyRepository>(),
        target: ReportTarget.item,
        id: item.id,
      ),
      onDeleted: (context) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.listingDeleted)));
        context.pop(true);
      },
      favoriteAction: (item) => FavoriteHeartButton(itemId: item.id, serverValue: item.isFavorite),
      footer: BlocProvider(
        create: (_) {
          final viewModel = SimilarItemsViewModel(getIt<DiscoveryRepository>(), id);
          unawaited(viewModel.load());
          return viewModel;
        },
        child: SimilarItemsSection(
          onOpenItem: (context, item) => ItemDetailsRoute(id: item.id).push<void>(context),
        ),
      ),
    ),
  );
}

String? _myUserId() => getIt<AuthRepository>().currentUser?.id;

/// The chat with an item's owner, opened from the item.
class ItemChatRoute extends GoRouteData with $ItemChatRoute {
  const ItemChatRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => _chat(itemId: id);
}

/// One chat, opened from the inbox (conversation id) or from an item (item id).
/// [isPane] when shown beside the inbox on a tablet.
Widget _chat({String? conversationId, String? itemId, bool isPane = false}) => BlocProvider(
  key: ValueKey(conversationId ?? itemId),
  create: (_) {
    final viewModel = ChatViewModel(
      getIt<ChatRepository>(),
      getIt<RealtimeClient>(),
      conversationId: conversationId ?? '',
      itemId: itemId,
      myUserId: _myUserId(),
    );
    unawaited(viewModel.start());
    return viewModel;
  },
  child: ChatView(
    isPane: isPane,
    myUserId: _myUserId(),
    picker: getIt<ImagePickerService>(),
    onOpenItem: _openItem,
    onOpenDeal: (context, dealId) => DealDetailsRoute(id: dealId).push<void>(context),
    onOpenMember: (context, userId) => SellerRoute(id: userId).push<void>(context),
    onReportMember: (context, userId) => reportFlow(
      context,
      safety: getIt<SafetyRepository>(),
      target: ReportTarget.user,
      id: userId,
    ),
    onOpenPhoto: (context, url) => Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PhotoGalleryView(
          photos: [ItemPhoto(id: 0, thumbUrl: url, mediumUrl: url, largeUrl: url)],
        ),
      ),
    ),
    pickMeetingPlace: (context, conversationId) =>
        MeetingPickerRoute(id: conversationId).push<PickedLocation>(context),
    onOpenMeetingPlace: (context, place) => Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MeetingPlaceView(
          place: place,
          onDirections: (uri) => unawaited(getIt<UrlOpener>().openExternal(uri)),
        ),
      ),
    ),
  ),
);

/// Writing an offer, a purchase, an exchange or a request for an item.
class DealComposerRoute extends GoRouteData with $DealComposerRoute {
  const DealComposerRoute({required this.id, this.kind = 'purchase'});

  final String id;
  final String kind;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      _composer(itemId: id, kind: DealKind.values.asNameMap()[kind] ?? DealKind.purchase);
}

Widget _composer({required String itemId, required DealKind kind, Deal? counterOf}) => BlocProvider(
  key: ValueKey((itemId, kind, counterOf?.id)),
  create: (_) {
    final viewModel = DealComposerViewModel(
      getIt<DealsRepository>(),
      getIt<ListingRepository>(),
      itemId: itemId,
      kind: kind,
      counterOf: counterOf,
    );
    unawaited(viewModel.load());
    return viewModel;
  },
  child: DealComposerView(
    currencyMinorUnit: getIt<AppConfigRepository>().current?.currencyMinorUnit ?? 2,
    onListItem: (context) => const SellRoute().push<void>(context),
    onSent: (context, deal) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.composerSent)));
      if (counterOf != null) {
        context.pop(true);
      } else {
        DealDetailsRoute(id: deal.id).pushReplacement(context);
      }
    },
  ),
);

@TypedGoRoute<DealDetailsRoute>(
  path: '/deals/:id',
  routes: [TypedGoRoute<DealCounterRoute>(path: 'counter')],
)
/// One deal with everything that can be done next.
class DealDetailsRoute extends GoRouteData with $DealDetailsRoute {
  const DealDetailsRoute({required this.id});

  final String id;

  static const _safetyTipsKey = 'safety.tips.seen';

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    key: ValueKey(id),
    create: (_) {
      final viewModel = DealDetailsViewModel(
        getIt<DealsRepository>(),
        getIt<RealtimeClient>(),
        id,
        myUserId: _myUserId(),
      );
      unawaited(viewModel.load());
      return viewModel;
    },
    child: DealDetailsView(
      paymentsEnabled: getIt<AppConfigRepository>().current?.paymentsEnabled ?? false,
      onOpenItem: _openItem,
      onOpenChat: (context, deal) => ChatRoute(id: deal.conversationId).push<void>(context),
      onCounter: (context, deal) async =>
          await DealCounterRoute(id: deal.id, $extra: deal).push<bool>(context) ?? false,
      onOpenCheckout: (context, checkout) async {
        await getIt<UrlOpener>().openInApp(checkout.url);
      },
      shouldShowSafetyTips: () async {
        final store = getIt<KeyValueStore>();
        if (store.getString(_safetyTipsKey) != null) return false;
        await store.setString(_safetyTipsKey, '1');
        return true;
      },
    ),
  );
}

/// Answering a deal with different terms.
class DealCounterRoute extends GoRouteData with $DealCounterRoute {
  const DealCounterRoute({required this.id, this.$extra});

  final String id;
  final Deal? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final deal = $extra;
    // A counter needs the deal it answers; without it (deep link) show the deal instead.
    if (deal == null) return DealDetailsRoute(id: id).build(context, state);
    return _composer(itemId: deal.item.id, kind: deal.kind, counterOf: deal);
  }
}

@TypedGoRoute<ChatRoute>(
  path: '/chats/:id',
  routes: [TypedGoRoute<MeetingPickerRoute>(path: 'meeting-place')],
)
/// One chat, opened from the inbox or a notification.
class ChatRoute extends GoRouteData with $ChatRoute {
  const ChatRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => _chat(conversationId: id);
}

/// Picks where to meet, starting roughly between the two members.
class MeetingPickerRoute extends GoRouteData with $MeetingPickerRoute {
  const MeetingPickerRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    key: ValueKey(id),
    create: (_) {
      final viewModel = LocationPickerViewModel(
        getIt<LocationRepository>(),
        getIt<DeviceLocationService>(),
        initialCenter: _homeCenter(),
      );
      unawaited(viewModel.loadIdeas(() => getIt<ChatRepository>().meetingIdeas(id)));
      return viewModel;
    },
    child: LocationPickerView(
      title: context.l10n.meetingPickTitle,
      confirmLabel: context.l10n.meetingSuggestHere,
      hint: context.l10n.meetingSafety,
    ),
  );
}

/// Everything that happened to the member's deals and searches.
@TypedGoRoute<NotificationsRoute>(path: '/notifications')
class NotificationsRoute extends GoRouteData with $NotificationsRoute {
  const NotificationsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = NotificationsViewModel(
        getIt<NotificationsRepository>(),
        getIt<BadgesViewModel>(),
      );
      unawaited(viewModel.refresh());
      return viewModel;
    },
    child: NotificationsView(
      onOpen: (context, notification) {
        if (notification.dealId != null) {
          unawaited(DealDetailsRoute(id: notification.dealId!).push<void>(context));
        } else if (notification.type == 'saved_search_match') {
          unawaited(const SavedSearchesRoute().push<void>(context));
        } else if (notification.conversationId != null) {
          unawaited(ChatRoute(id: notification.conversationId!).push<void>(context));
        }
      },
    ),
  );
}

/// Changing one of the member's own items.
class ItemEditRoute extends GoRouteData with $ItemEditRoute {
  const ItemEditRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => _editor(context, id);
}

/// An item's photos in full screen.
class ItemPhotosRoute extends GoRouteData with $ItemPhotosRoute {
  const ItemPhotosRoute({required this.id, this.index = 0, this.$extra});

  final String id;
  final int index;
  final List<ItemPhoto>? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PhotoGalleryView(photos: $extra ?? const [], initialIndex: index);
}

@TypedGoRoute<SellerRoute>(
  path: '/users/:id',
  routes: [TypedGoRoute<SellerReviewsRoute>(path: 'reviews')],
)
/// Another member's public profile and items.
class SellerRoute extends GoRouteData with $SellerRoute {
  const SellerRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => MultiBlocProvider(
    key: ValueKey(id),
    providers: [
      BlocProvider(
        create: (_) {
          final viewModel = SellerProfileViewModel(getIt<ListingRepository>(), id);
          unawaited(viewModel.load());
          return viewModel;
        },
      ),
      BlocProvider(
        create: (_) {
          final viewModel = SellerItemsViewModel(getIt<ListingRepository>(), id);
          unawaited(viewModel.refresh());
          return viewModel;
        },
      ),
    ],
    child: SellerProfileView(
      onOpenItem: (context, item) => ItemDetailsRoute(id: item.id).push<void>(context),
      onOpenReviews: (context) => SellerReviewsRoute(id: id).push<void>(context),
      onReport: (context) =>
          reportFlow(context, safety: getIt<SafetyRepository>(), target: ReportTarget.user, id: id),
    ),
  );
}

/// What others wrote about a member.
class SellerReviewsRoute extends GoRouteData with $SellerReviewsRoute {
  const SellerReviewsRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    key: ValueKey(id),
    create: (_) {
      final viewModel = ReviewsViewModel(getIt<DealsRepository>(), id);
      unawaited(viewModel.refresh());
      return viewModel;
    },
    child: const ReviewsView(),
  );
}

// ---------------------------------------------------------------- tabs

@TypedStatefulShellRoute<MainShellRoute>(
  branches: [
    TypedStatefulShellBranch<HomeBranch>(routes: [TypedGoRoute<HomeRoute>(path: '/home')]),
    TypedStatefulShellBranch<SearchBranch>(routes: [TypedGoRoute<SearchRoute>(path: '/search')]),
    TypedStatefulShellBranch<DealsBranch>(routes: [TypedGoRoute<DealsRoute>(path: '/deals')]),
    TypedStatefulShellBranch<ProfileBranch>(
      routes: [
        TypedGoRoute<ProfileRoute>(
          path: '/profile',
          routes: [
            TypedGoRoute<EditProfileRoute>(path: 'edit'),
            TypedGoRoute<MyListingsRoute>(path: 'listings'),
            TypedGoRoute<WalletRoute>(
              path: 'wallet',
              routes: [TypedGoRoute<PayoutRoute>(path: 'withdraw')],
            ),
            TypedGoRoute<InvoicesRoute>(path: 'invoices'),
            TypedGoRoute<BlockedRoute>(path: 'blocked'),
            TypedGoRoute<MySizesRoute>(path: 'sizes'),
            TypedGoRoute<AddressesRoute>(
              path: 'places',
              routes: [TypedGoRoute<AddressEditRoute>(path: 'edit')],
            ),
            TypedGoRoute<VerifyPhoneRoute>(
              path: 'verify-phone',
              routes: [TypedGoRoute<VerifyPhoneCodeRoute>(path: 'code')],
            ),
            TypedGoRoute<SettingsRoute>(
              path: 'settings',
              routes: [TypedGoRoute<DeleteAccountRoute>(path: 'delete-account')],
            ),
            TypedGoRoute<DesignGalleryRoute>(path: 'design-system'),
          ],
        ),
      ],
    ),
  ],
)
/// The four main tabs and the navigation around them.
class MainShellRoute extends StatefulShellRouteData {
  const MainShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => AppShell(navigationShell: navigationShell, connectivity: getIt<ConnectivityService>());
}

/// Keeps the Home tab's own page history.
class HomeBranch extends StatefulShellBranchData {
  const HomeBranch();
}

/// Keeps the Search tab's own page history.
class SearchBranch extends StatefulShellBranchData {
  const SearchBranch();
}

/// Keeps the Inbox tab's own page history.
class DealsBranch extends StatefulShellBranchData {
  const DealsBranch();
}

/// Keeps the Profile tab's own page history.
class ProfileBranch extends StatefulShellBranchData {
  const ProfileBranch();
}

/// The Home tab.
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => HomeView(
    createFeed: (feed) {
      final signedIn = getIt<AuthRepository>().currentUser != null;
      return ItemFeedViewModel(
        getIt<DiscoveryRepository>(),
        getIt<SearchAreaRepository>(),
        filters: switch (feed) {
          HomeFeed.nearby => const SearchFilters(radiusKm: DiscoveryConfig.nearbyRadiusKm),
          HomeFeed.newest => const SearchFilters(),
          HomeFeed.forYou => SearchFilters(mySizes: signedIn),
        },
        sort: switch (feed) {
          HomeFeed.nearby => ItemSort.nearest,
          HomeFeed.newest => ItemSort.newest,
          // Members get new items in their sizes; guests get what is popular.
          HomeFeed.forYou => signedIn ? ItemSort.newest : ItemSort.popular,
        },
      );
    },
    onOpenItem: _openItem,
    onOpenMap: (context) => const MapRoute().push<void>(context),
    onOpenFavorites: (context) => const FavoritesRoute().push<void>(context),
  );
}

void _openItem(BuildContext context, ItemCard item) =>
    ItemDetailsRoute(id: item.id).push<void>(context);

/// The Search tab.
class SearchRoute extends GoRouteData with $SearchRoute {
  const SearchRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => _search(null);
}

/// Search, either the tab (no filters) or a saved search opened from the list.
Widget _search(SearchFilters? initial) {
  final auth = getIt<AuthRepository>();
  return BlocProvider(
    create: (_) => SearchViewModel(
      getIt<DiscoveryRepository>(),
      getIt<RecentSearchesStore>(),
      initialFilters: initial,
    ),
    child: SearchView(
      createResults: (filters, sort) => ItemFeedViewModel(
        getIt<DiscoveryRepository>(),
        getIt<SearchAreaRepository>(),
        filters: filters,
        sort: sort,
      ),
      createFilters: (filters) => FilterSheetViewModel(
        getIt<CatalogRepository>(),
        getIt<DiscoveryRepository>(),
        getIt<SearchAreaRepository>(),
        filters,
      ),
      onOpenItem: _openItem,
      onOpenMap: (context, filters) => MapRoute($extra: filters).push<void>(context),
      isSignedIn: () => auth.currentUser != null,
      onNeedsSignIn: (context) => const SignInRoute().push<void>(context),
    ),
  );
}

/// Search opened with filters already set, e.g. from a saved search.
@TypedGoRoute<SearchResultsRoute>(path: '/results')
class SearchResultsRoute extends GoRouteData with $SearchResultsRoute {
  const SearchResultsRoute({this.$extra});

  final SearchFilters? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      _search($extra ?? const SearchFilters());
}

/// Items on the map.
@TypedGoRoute<MapRoute>(path: '/map')
class MapRoute extends GoRouteData with $MapRoute {
  const MapRoute({this.$extra});

  final SearchFilters? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final home = getIt<OnboardingRepository>().homeCity;
    return BlocProvider(
      create: (_) {
        final viewModel = MapSearchViewModel(
          getIt<DiscoveryRepository>(),
          getIt<SearchAreaRepository>(),
          filters: $extra ?? const SearchFilters(),
          fallbackCenter: GeoPoint(
            home?.latitude ?? MapConfig.defaultLatitude,
            home?.longitude ?? MapConfig.defaultLongitude,
          ),
        );
        unawaited(viewModel.start());
        return viewModel;
      },
      child: MapSearchView(
        onOpenItem: (context, id) => ItemDetailsRoute(id: id).push<void>(context),
      ),
    );
  }
}

/// Items the member saved.
@TypedGoRoute<FavoritesRoute>(path: '/favorites')
class FavoritesRoute extends GoRouteData with $FavoritesRoute {
  const FavoritesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = FavoritesViewModel(
        getIt<DiscoveryRepository>(),
        getIt<FavoritesRepository>(),
      );
      unawaited(viewModel.refresh());
      return viewModel;
    },
    child: const FavoritesView(onOpenItem: _openItem),
  );
}

/// Saved searches and their alerts.
@TypedGoRoute<SavedSearchesRoute>(path: '/saved-searches')
class SavedSearchesRoute extends GoRouteData with $SavedSearchesRoute {
  const SavedSearchesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = SavedSearchesViewModel(getIt<DiscoveryRepository>());
      unawaited(viewModel.load());
      return viewModel;
    },
    child: SavedSearchesView(
      onOpen: (context, search) => SearchResultsRoute($extra: search.filters).push<void>(context),
    ),
  );
}

/// The Inbox tab: chats and offers.
class DealsRoute extends GoRouteData with $DealsRoute {
  const DealsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      BlocBuilder<SessionViewModel, SessionState>(
        buildWhen: (a, b) => a.isSignedIn != b.isSignedIn,
        builder: (context, session) => InboxView(
          chatPane: (id) => _chat(conversationId: id, isPane: true),
          key: ValueKey(session.user?.id),
          isSignedIn: session.isSignedIn,
          createInbox: () => InboxViewModel(
            getIt<ChatRepository>(),
            getIt<RealtimeClient>(),
            myUserId: _myUserId(),
          ),
          createDeals: (role, {required open}) => DealsListViewModel(
            getIt<DealsRepository>(),
            getIt<RealtimeClient>(),
            role: role,
            open: open,
            myUserId: _myUserId(),
          ),
          onOpenChat: (context, conversation) async {
            await ChatRoute(id: conversation.id).push<void>(context);
            unawaited(getIt<BadgesViewModel>().refresh());
          },
          onOpenDeal: (context, deal) => DealDetailsRoute(id: deal.id).push<void>(context),
          onOpenNotifications: (context) => const NotificationsRoute().push<void>(context),
          onSignIn: (context) => const SignInRoute().push<void>(context),
        ),
      );
}

/// The Profile tab.
class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProfileHubView(flavor: getIt<AppEnvironment>().flavor);
}

/// The member's money: available, held and history.
class WalletRoute extends GoRouteData with $WalletRoute {
  const WalletRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) {
          final viewModel = WalletViewModel(getIt<WalletRepository>());
          unawaited(viewModel.load());
          return viewModel;
        },
      ),
      BlocProvider(
        create: (_) {
          final viewModel = WalletEntriesViewModel(getIt<WalletRepository>());
          unawaited(viewModel.refresh());
          return viewModel;
        },
      ),
    ],
    child: WalletView(
      onWithdraw: (context, summary) async =>
          await PayoutRoute($extra: summary).push<bool>(context) ?? false,
      onOpenInvoices: (context) => const InvoicesRoute().push<void>(context),
    ),
  );
}

/// Withdrawing money from the wallet.
class PayoutRoute extends GoRouteData with $PayoutRoute {
  const PayoutRoute({this.$extra});

  final WalletSummary? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final summary = $extra;
    // Opened without a fresh balance (deep link): go through the wallet first.
    if (summary == null) return const WalletRoute().build(context, state);
    return BlocProvider(
      create: (_) => PayoutFormViewModel(getIt<WalletRepository>(), summary),
      child: PayoutFormView(onDone: (context) => context.pop(true)),
    );
  }
}

/// Members this member blocked.
class BlockedRoute extends GoRouteData with $BlockedRoute {
  const BlockedRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = BlockedViewModel(getIt<SafetyRepository>());
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const BlockedView(),
  );
}

/// Receipts and commission invoices.
class InvoicesRoute extends GoRouteData with $InvoicesRoute {
  const InvoicesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = InvoicesViewModel(getIt<WalletRepository>());
      unawaited(viewModel.refresh());
      return viewModel;
    },
    child: InvoicesView(onOpenPdf: (url) => getIt<UrlOpener>().openInApp(url)),
  );
}

/// The member's own items by status.
class MyListingsRoute extends GoRouteData with $MyListingsRoute {
  const MyListingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => MyListingsView(
    createViewModel: (tab) => MyListingsViewModel(getIt<ListingRepository>(), tab),
    onAdd: () => const SellRoute().push<void>(context),
    onOpen: (context, item) async {
      if (item.status == ItemStatus.draft) {
        await ItemEditRoute(id: item.id).push<bool>(context);
      } else {
        await ItemDetailsRoute(id: item.id).push<bool>(context);
      }
    },
  );
}

/// Name, photo, city and a few words about the member.
class EditProfileRoute extends GoRouteData with $EditProfileRoute {
  const EditProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = getIt<EditProfileViewModel>();
      unawaited(viewModel.loadCities());
      return viewModel;
    },
    child: const EditProfileView(),
  );
}

/// The sizes the member wears.
class MySizesRoute extends GoRouteData with $MySizesRoute {
  const MySizesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = getIt<MySizesViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const MySizesView(),
  );
}

/// Saved places such as Home and Work.
class AddressesRoute extends GoRouteData with $AddressesRoute {
  const AddressesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = getIt<AddressesViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const AddressesView(),
  );
}

/// Adding or changing a saved place.
class AddressEditRoute extends GoRouteData with $AddressEditRoute {
  const AddressEditRoute({this.addressId, this.$extra});

  final String? addressId;
  final Address? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) => AddressEditViewModel(
      getIt<ProfileRepository>(),
      existing: $extra,
      defaultLabel: context.l10n.placeHome,
    ),
    child: const AddressEditView(),
  );
}

/// Confirming a phone number for a member who is already signed in.
class VerifyPhoneRoute extends GoRouteData with $VerifyPhoneRoute {
  const VerifyPhoneRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) => PhoneEntryViewModel(getIt<ProfileRepository>().sendPhoneCode),
    child: PhoneEntryView(
      title: context.l10n.verifyPhoneTitle,
      subtitle: context.l10n.verifyPhoneSubtitle,
      onCodeSent: (context, phone, resendIn) =>
          VerifyPhoneCodeRoute(phone: phone, resendIn: resendIn.inSeconds).push<void>(context),
    ),
  );
}

/// The SMS code for [VerifyPhoneRoute].
class VerifyPhoneCodeRoute extends GoRouteData with $VerifyPhoneCodeRoute {
  const VerifyPhoneCodeRoute({required this.phone, this.resendIn = 60});

  final String phone;
  final int resendIn;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final profile = getIt<ProfileRepository>();
    return BlocProvider(
      create: (_) => OtpViewModel(
        phone: phone,
        resendIn: Duration(seconds: resendIn),
        sendCode: profile.sendPhoneCode,
        verify: (phone, code) async => switch (await profile.verifyPhone(phone, code)) {
          Ok(:final value) => Ok(SignInResult(user: value, isNewUser: false)),
          Err(:final failure) => Err(failure),
        },
      ),
      child: OtpView(
        onVerified: (context, _) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(context.l10n.phoneVerifiedMessage)));
          const ProfileRoute().go(context);
        },
      ),
    );
  }
}

/// Language, appearance, legal pages and account deletion.
class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => FutureBuilder<String>(
    future: getIt<AppInfoService>().version(),
    builder: (context, snapshot) => SettingsView(appVersion: snapshot.data ?? ''),
  );
}

/// Downloading the member's data and deleting the account.
class DeleteAccountRoute extends GoRouteData with $DeleteAccountRoute {
  const DeleteAccountRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BlocProvider(
    create: (_) {
      final viewModel = getIt<DeleteAccountViewModel>();
      unawaited(viewModel.loadExport());
      return viewModel;
    },
    child: DeleteAccountView(onOpenLink: (url) => getIt<UrlOpener>().openExternal(Uri.parse(url))),
  );
}

/// Dev and staging only: every design token and shared widget in one place.
class DesignGalleryRoute extends GoRouteData with $DesignGalleryRoute {
  const DesignGalleryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const DesignGalleryView();
}
