// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $introRoute,
  $forceUpdateRoute,
  $maintenanceRoute,
  $onboardingRoute,
  $signInRoute,
  $legalRoute,
  $locationPickerRoute,
  $sellRoute,
  $itemDetailsRoute,
  $dealDetailsRoute,
  $chatRoute,
  $notificationsRoute,
  $sellerRoute,
  $mainShellRoute,
  $searchResultsRoute,
  $mapRoute,
  $favoritesRoute,
  $savedSearchesRoute,
];

RouteBase get $introRoute =>
    GoRouteData.$route(path: '/', hasOverriddenOnExit: false, factory: $IntroRoute._fromState);

mixin $IntroRoute on GoRouteData {
  static IntroRoute _fromState(GoRouterState state) =>
      IntroRoute(from: state.uri.queryParameters['from']);

  IntroRoute get _self => this as IntroRoute;

  @override
  String get location =>
      GoRouteData.$location('/', queryParams: {if (_self.from != null) 'from': _self.from});

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $forceUpdateRoute => GoRouteData.$route(
  path: '/update',
  hasOverriddenOnExit: false,
  factory: $ForceUpdateRoute._fromState,
);

mixin $ForceUpdateRoute on GoRouteData {
  static ForceUpdateRoute _fromState(GoRouterState state) =>
      ForceUpdateRoute(storeUrl: state.uri.queryParameters['store-url']);

  ForceUpdateRoute get _self => this as ForceUpdateRoute;

  @override
  String get location => GoRouteData.$location(
    '/update',
    queryParams: {if (_self.storeUrl != null) 'store-url': _self.storeUrl},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $maintenanceRoute => GoRouteData.$route(
  path: '/maintenance',
  hasOverriddenOnExit: false,
  factory: $MaintenanceRoute._fromState,
);

mixin $MaintenanceRoute on GoRouteData {
  static MaintenanceRoute _fromState(GoRouterState state) => const MaintenanceRoute();

  @override
  String get location => GoRouteData.$location('/maintenance');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingRoute => GoRouteData.$route(
  path: '/onboarding',
  hasOverriddenOnExit: false,
  factory: $OnboardingRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'location',
      hasOverriddenOnExit: false,
      factory: $LocationPermissionRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'city',
      hasOverriddenOnExit: false,
      factory: $CityPickerRoute._fromState,
    ),
  ],
);

mixin $OnboardingRoute on GoRouteData {
  static OnboardingRoute _fromState(GoRouterState state) => const OnboardingRoute();

  @override
  String get location => GoRouteData.$location('/onboarding');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $LocationPermissionRoute on GoRouteData {
  static LocationPermissionRoute _fromState(GoRouterState state) => const LocationPermissionRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/location');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $CityPickerRoute on GoRouteData {
  static CityPickerRoute _fromState(GoRouterState state) => const CityPickerRoute();

  @override
  String get location => GoRouteData.$location('/onboarding/city');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $signInRoute => GoRouteData.$route(
  path: '/auth',
  hasOverriddenOnExit: false,
  factory: $SignInRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'phone',
      hasOverriddenOnExit: false,
      factory: $PhoneEntryRoute._fromState,
    ),
    GoRouteData.$route(path: 'code', hasOverriddenOnExit: false, factory: $OtpRoute._fromState),
    GoRouteData.$route(
      path: 'email',
      hasOverriddenOnExit: false,
      factory: $EmailAuthRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'forgot',
      hasOverriddenOnExit: false,
      factory: $ForgotPasswordRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'complete-profile',
      hasOverriddenOnExit: false,
      factory: $CompleteProfileRoute._fromState,
    ),
  ],
);

mixin $SignInRoute on GoRouteData {
  static SignInRoute _fromState(GoRouterState state) => const SignInRoute();

  @override
  String get location => GoRouteData.$location('/auth');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $PhoneEntryRoute on GoRouteData {
  static PhoneEntryRoute _fromState(GoRouterState state) => const PhoneEntryRoute();

  @override
  String get location => GoRouteData.$location('/auth/phone');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $OtpRoute on GoRouteData {
  static OtpRoute _fromState(GoRouterState state) => OtpRoute(
    phone: state.uri.queryParameters['phone']!,
    resendIn: _$convertMapValue('resend-in', state.uri.queryParameters, int.parse) ?? 60,
  );

  OtpRoute get _self => this as OtpRoute;

  @override
  String get location => GoRouteData.$location(
    '/auth/code',
    queryParams: {
      'phone': _self.phone,
      if (_self.resendIn != 60) 'resend-in': _self.resendIn.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $EmailAuthRoute on GoRouteData {
  static EmailAuthRoute _fromState(GoRouterState state) => const EmailAuthRoute();

  @override
  String get location => GoRouteData.$location('/auth/email');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ForgotPasswordRoute on GoRouteData {
  static ForgotPasswordRoute _fromState(GoRouterState state) => const ForgotPasswordRoute();

  @override
  String get location => GoRouteData.$location('/auth/forgot');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $CompleteProfileRoute on GoRouteData {
  static CompleteProfileRoute _fromState(GoRouterState state) => const CompleteProfileRoute();

  @override
  String get location => GoRouteData.$location('/auth/complete-profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

T? _$convertMapValue<T>(String key, Map<String, String> map, T? Function(String) converter) {
  final value = map[key];
  return value == null ? null : converter(value);
}

RouteBase get $legalRoute => GoRouteData.$route(
  path: '/legal/:slug',
  hasOverriddenOnExit: false,
  factory: $LegalRoute._fromState,
);

mixin $LegalRoute on GoRouteData {
  static LegalRoute _fromState(GoRouterState state) =>
      LegalRoute(slug: state.pathParameters['slug']!);

  LegalRoute get _self => this as LegalRoute;

  @override
  String get location => GoRouteData.$location('/legal/${Uri.encodeComponent(_self.slug)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $locationPickerRoute => GoRouteData.$route(
  path: '/location-picker',
  hasOverriddenOnExit: false,
  factory: $LocationPickerRoute._fromState,
);

mixin $LocationPickerRoute on GoRouteData {
  static LocationPickerRoute _fromState(GoRouterState state) => LocationPickerRoute(
    lat: _$convertMapValue('lat', state.uri.queryParameters, double.tryParse),
    lng: _$convertMapValue('lng', state.uri.queryParameters, double.tryParse),
  );

  LocationPickerRoute get _self => this as LocationPickerRoute;

  @override
  String get location => GoRouteData.$location(
    '/location-picker',
    queryParams: {
      if (_self.lat != null) 'lat': _self.lat!.toString(),
      if (_self.lng != null) 'lng': _self.lng!.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $sellRoute =>
    GoRouteData.$route(path: '/sell', hasOverriddenOnExit: false, factory: $SellRoute._fromState);

mixin $SellRoute on GoRouteData {
  static SellRoute _fromState(GoRouterState state) => const SellRoute();

  @override
  String get location => GoRouteData.$location('/sell');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $itemDetailsRoute => GoRouteData.$route(
  path: '/items/:id',
  hasOverriddenOnExit: false,
  factory: $ItemDetailsRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'edit',
      hasOverriddenOnExit: false,
      factory: $ItemEditRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'photos',
      hasOverriddenOnExit: false,
      factory: $ItemPhotosRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'chat',
      hasOverriddenOnExit: false,
      factory: $ItemChatRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'deal',
      hasOverriddenOnExit: false,
      factory: $DealComposerRoute._fromState,
    ),
  ],
);

mixin $ItemDetailsRoute on GoRouteData {
  static ItemDetailsRoute _fromState(GoRouterState state) =>
      ItemDetailsRoute(id: state.pathParameters['id']!);

  ItemDetailsRoute get _self => this as ItemDetailsRoute;

  @override
  String get location => GoRouteData.$location('/items/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ItemEditRoute on GoRouteData {
  static ItemEditRoute _fromState(GoRouterState state) =>
      ItemEditRoute(id: state.pathParameters['id']!);

  ItemEditRoute get _self => this as ItemEditRoute;

  @override
  String get location => GoRouteData.$location('/items/${Uri.encodeComponent(_self.id)}/edit');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ItemPhotosRoute on GoRouteData {
  static ItemPhotosRoute _fromState(GoRouterState state) => ItemPhotosRoute(
    id: state.pathParameters['id']!,
    index: _$convertMapValue('index', state.uri.queryParameters, int.parse) ?? 0,
    $extra: state.extra as List<ItemPhoto>?,
  );

  ItemPhotosRoute get _self => this as ItemPhotosRoute;

  @override
  String get location => GoRouteData.$location(
    '/items/${Uri.encodeComponent(_self.id)}/photos',
    queryParams: {if (_self.index != 0) 'index': _self.index.toString()},
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) => context.replace(location, extra: _self.$extra);
}

mixin $ItemChatRoute on GoRouteData {
  static ItemChatRoute _fromState(GoRouterState state) =>
      ItemChatRoute(id: state.pathParameters['id']!);

  ItemChatRoute get _self => this as ItemChatRoute;

  @override
  String get location => GoRouteData.$location('/items/${Uri.encodeComponent(_self.id)}/chat');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DealComposerRoute on GoRouteData {
  static DealComposerRoute _fromState(GoRouterState state) => DealComposerRoute(
    id: state.pathParameters['id']!,
    kind: state.uri.queryParameters['kind'] ?? 'purchase',
  );

  DealComposerRoute get _self => this as DealComposerRoute;

  @override
  String get location => GoRouteData.$location(
    '/items/${Uri.encodeComponent(_self.id)}/deal',
    queryParams: {if (_self.kind != 'purchase') 'kind': _self.kind},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $dealDetailsRoute => GoRouteData.$route(
  path: '/deals/:id',
  hasOverriddenOnExit: false,
  factory: $DealDetailsRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'counter',
      hasOverriddenOnExit: false,
      factory: $DealCounterRoute._fromState,
    ),
  ],
);

mixin $DealDetailsRoute on GoRouteData {
  static DealDetailsRoute _fromState(GoRouterState state) =>
      DealDetailsRoute(id: state.pathParameters['id']!);

  DealDetailsRoute get _self => this as DealDetailsRoute;

  @override
  String get location => GoRouteData.$location('/deals/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DealCounterRoute on GoRouteData {
  static DealCounterRoute _fromState(GoRouterState state) =>
      DealCounterRoute(id: state.pathParameters['id']!, $extra: state.extra as Deal?);

  DealCounterRoute get _self => this as DealCounterRoute;

  @override
  String get location => GoRouteData.$location('/deals/${Uri.encodeComponent(_self.id)}/counter');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) => context.replace(location, extra: _self.$extra);
}

RouteBase get $chatRoute => GoRouteData.$route(
  path: '/chats/:id',
  hasOverriddenOnExit: false,
  factory: $ChatRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'meeting-place',
      hasOverriddenOnExit: false,
      factory: $MeetingPickerRoute._fromState,
    ),
  ],
);

mixin $ChatRoute on GoRouteData {
  static ChatRoute _fromState(GoRouterState state) => ChatRoute(id: state.pathParameters['id']!);

  ChatRoute get _self => this as ChatRoute;

  @override
  String get location => GoRouteData.$location('/chats/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $MeetingPickerRoute on GoRouteData {
  static MeetingPickerRoute _fromState(GoRouterState state) =>
      MeetingPickerRoute(id: state.pathParameters['id']!);

  MeetingPickerRoute get _self => this as MeetingPickerRoute;

  @override
  String get location =>
      GoRouteData.$location('/chats/${Uri.encodeComponent(_self.id)}/meeting-place');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $notificationsRoute => GoRouteData.$route(
  path: '/notifications',
  hasOverriddenOnExit: false,
  factory: $NotificationsRoute._fromState,
);

mixin $NotificationsRoute on GoRouteData {
  static NotificationsRoute _fromState(GoRouterState state) => const NotificationsRoute();

  @override
  String get location => GoRouteData.$location('/notifications');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $sellerRoute => GoRouteData.$route(
  path: '/users/:id',
  hasOverriddenOnExit: false,
  factory: $SellerRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'reviews',
      hasOverriddenOnExit: false,
      factory: $SellerReviewsRoute._fromState,
    ),
  ],
);

mixin $SellerRoute on GoRouteData {
  static SellerRoute _fromState(GoRouterState state) =>
      SellerRoute(id: state.pathParameters['id']!);

  SellerRoute get _self => this as SellerRoute;

  @override
  String get location => GoRouteData.$location('/users/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SellerReviewsRoute on GoRouteData {
  static SellerReviewsRoute _fromState(GoRouterState state) =>
      SellerReviewsRoute(id: state.pathParameters['id']!);

  SellerReviewsRoute get _self => this as SellerReviewsRoute;

  @override
  String get location => GoRouteData.$location('/users/${Uri.encodeComponent(_self.id)}/reviews');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $mainShellRoute => StatefulShellRouteData.$route(
  factory: $MainShellRouteExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/home',
          hasOverriddenOnExit: false,
          factory: $HomeRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/search',
          hasOverriddenOnExit: false,
          factory: $SearchRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/deals',
          hasOverriddenOnExit: false,
          factory: $DealsRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/profile',
          hasOverriddenOnExit: false,
          factory: $ProfileRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'edit',
              hasOverriddenOnExit: false,
              factory: $EditProfileRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'listings',
              hasOverriddenOnExit: false,
              factory: $MyListingsRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'wallet',
              hasOverriddenOnExit: false,
              factory: $WalletRoute._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'withdraw',
                  hasOverriddenOnExit: false,
                  factory: $PayoutRoute._fromState,
                ),
              ],
            ),
            GoRouteData.$route(
              path: 'invoices',
              hasOverriddenOnExit: false,
              factory: $InvoicesRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'blocked',
              hasOverriddenOnExit: false,
              factory: $BlockedRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'sizes',
              hasOverriddenOnExit: false,
              factory: $MySizesRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'places',
              hasOverriddenOnExit: false,
              factory: $AddressesRoute._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'edit',
                  hasOverriddenOnExit: false,
                  factory: $AddressEditRoute._fromState,
                ),
              ],
            ),
            GoRouteData.$route(
              path: 'verify-phone',
              hasOverriddenOnExit: false,
              factory: $VerifyPhoneRoute._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'code',
                  hasOverriddenOnExit: false,
                  factory: $VerifyPhoneCodeRoute._fromState,
                ),
              ],
            ),
            GoRouteData.$route(
              path: 'settings',
              hasOverriddenOnExit: false,
              factory: $SettingsRoute._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'delete-account',
                  hasOverriddenOnExit: false,
                  factory: $DeleteAccountRoute._fromState,
                ),
              ],
            ),
            GoRouteData.$route(
              path: 'design-system',
              hasOverriddenOnExit: false,
              factory: $DesignGalleryRoute._fromState,
            ),
          ],
        ),
      ],
    ),
  ],
);

extension $MainShellRouteExtension on MainShellRoute {
  static MainShellRoute _fromState(GoRouterState state) => const MainShellRoute();
}

mixin $HomeRoute on GoRouteData {
  static HomeRoute _fromState(GoRouterState state) => const HomeRoute();

  @override
  String get location => GoRouteData.$location('/home');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SearchRoute on GoRouteData {
  static SearchRoute _fromState(GoRouterState state) => const SearchRoute();

  @override
  String get location => GoRouteData.$location('/search');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DealsRoute on GoRouteData {
  static DealsRoute _fromState(GoRouterState state) => const DealsRoute();

  @override
  String get location => GoRouteData.$location('/deals');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProfileRoute on GoRouteData {
  static ProfileRoute _fromState(GoRouterState state) => const ProfileRoute();

  @override
  String get location => GoRouteData.$location('/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $EditProfileRoute on GoRouteData {
  static EditProfileRoute _fromState(GoRouterState state) => const EditProfileRoute();

  @override
  String get location => GoRouteData.$location('/profile/edit');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $MyListingsRoute on GoRouteData {
  static MyListingsRoute _fromState(GoRouterState state) => const MyListingsRoute();

  @override
  String get location => GoRouteData.$location('/profile/listings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $WalletRoute on GoRouteData {
  static WalletRoute _fromState(GoRouterState state) => const WalletRoute();

  @override
  String get location => GoRouteData.$location('/profile/wallet');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $PayoutRoute on GoRouteData {
  static PayoutRoute _fromState(GoRouterState state) =>
      PayoutRoute($extra: state.extra as WalletSummary?);

  PayoutRoute get _self => this as PayoutRoute;

  @override
  String get location => GoRouteData.$location('/profile/wallet/withdraw');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) => context.replace(location, extra: _self.$extra);
}

mixin $InvoicesRoute on GoRouteData {
  static InvoicesRoute _fromState(GoRouterState state) => const InvoicesRoute();

  @override
  String get location => GoRouteData.$location('/profile/invoices');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $BlockedRoute on GoRouteData {
  static BlockedRoute _fromState(GoRouterState state) => const BlockedRoute();

  @override
  String get location => GoRouteData.$location('/profile/blocked');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $MySizesRoute on GoRouteData {
  static MySizesRoute _fromState(GoRouterState state) => const MySizesRoute();

  @override
  String get location => GoRouteData.$location('/profile/sizes');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AddressesRoute on GoRouteData {
  static AddressesRoute _fromState(GoRouterState state) => const AddressesRoute();

  @override
  String get location => GoRouteData.$location('/profile/places');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AddressEditRoute on GoRouteData {
  static AddressEditRoute _fromState(GoRouterState state) => AddressEditRoute(
    addressId: state.uri.queryParameters['address-id'],
    $extra: state.extra as Address?,
  );

  AddressEditRoute get _self => this as AddressEditRoute;

  @override
  String get location => GoRouteData.$location(
    '/profile/places/edit',
    queryParams: {if (_self.addressId != null) 'address-id': _self.addressId},
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) => context.replace(location, extra: _self.$extra);
}

mixin $VerifyPhoneRoute on GoRouteData {
  static VerifyPhoneRoute _fromState(GoRouterState state) => const VerifyPhoneRoute();

  @override
  String get location => GoRouteData.$location('/profile/verify-phone');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $VerifyPhoneCodeRoute on GoRouteData {
  static VerifyPhoneCodeRoute _fromState(GoRouterState state) => VerifyPhoneCodeRoute(
    phone: state.uri.queryParameters['phone']!,
    resendIn: _$convertMapValue('resend-in', state.uri.queryParameters, int.parse) ?? 60,
  );

  VerifyPhoneCodeRoute get _self => this as VerifyPhoneCodeRoute;

  @override
  String get location => GoRouteData.$location(
    '/profile/verify-phone/code',
    queryParams: {
      'phone': _self.phone,
      if (_self.resendIn != 60) 'resend-in': _self.resendIn.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingsRoute on GoRouteData {
  static SettingsRoute _fromState(GoRouterState state) => const SettingsRoute();

  @override
  String get location => GoRouteData.$location('/profile/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DeleteAccountRoute on GoRouteData {
  static DeleteAccountRoute _fromState(GoRouterState state) => const DeleteAccountRoute();

  @override
  String get location => GoRouteData.$location('/profile/settings/delete-account');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DesignGalleryRoute on GoRouteData {
  static DesignGalleryRoute _fromState(GoRouterState state) => const DesignGalleryRoute();

  @override
  String get location => GoRouteData.$location('/profile/design-system');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $searchResultsRoute => GoRouteData.$route(
  path: '/results',
  hasOverriddenOnExit: false,
  factory: $SearchResultsRoute._fromState,
);

mixin $SearchResultsRoute on GoRouteData {
  static SearchResultsRoute _fromState(GoRouterState state) =>
      SearchResultsRoute($extra: state.extra as SearchFilters?);

  SearchResultsRoute get _self => this as SearchResultsRoute;

  @override
  String get location => GoRouteData.$location('/results');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) => context.replace(location, extra: _self.$extra);
}

RouteBase get $mapRoute =>
    GoRouteData.$route(path: '/map', hasOverriddenOnExit: false, factory: $MapRoute._fromState);

mixin $MapRoute on GoRouteData {
  static MapRoute _fromState(GoRouterState state) =>
      MapRoute($extra: state.extra as SearchFilters?);

  MapRoute get _self => this as MapRoute;

  @override
  String get location => GoRouteData.$location('/map');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) => context.replace(location, extra: _self.$extra);
}

RouteBase get $favoritesRoute => GoRouteData.$route(
  path: '/favorites',
  hasOverriddenOnExit: false,
  factory: $FavoritesRoute._fromState,
);

mixin $FavoritesRoute on GoRouteData {
  static FavoritesRoute _fromState(GoRouterState state) => const FavoritesRoute();

  @override
  String get location => GoRouteData.$location('/favorites');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $savedSearchesRoute => GoRouteData.$route(
  path: '/saved-searches',
  hasOverriddenOnExit: false,
  factory: $SavedSearchesRoute._fromState,
);

mixin $SavedSearchesRoute on GoRouteData {
  static SavedSearchesRoute _fromState(GoRouterState state) => const SavedSearchesRoute();

  @override
  String get location => GoRouteData.$location('/saved-searches');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
