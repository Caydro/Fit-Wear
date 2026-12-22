// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:fit_wear/core/auth/token_refresher.dart' as _i1010;
import 'package:fit_wear/core/auth/token_store.dart' as _i264;
import 'package:fit_wear/core/config/app_flavor.dart' as _i529;
import 'package:fit_wear/core/di/register_module.dart' as _i787;
import 'package:fit_wear/core/error/error_mapper.dart' as _i145;
import 'package:fit_wear/core/network/api_client.dart' as _i202;
import 'package:fit_wear/core/network/resilience/single_flight.dart' as _i162;
import 'package:fit_wear/core/realtime/realtime_client.dart' as _i685;
import 'package:fit_wear/core/services/app_info_service.dart' as _i196;
import 'package:fit_wear/core/services/connectivity_service.dart' as _i355;
import 'package:fit_wear/core/services/crash_reporter.dart' as _i598;
import 'package:fit_wear/core/services/current_locale.dart' as _i257;
import 'package:fit_wear/core/services/image_picker_service.dart' as _i125;
import 'package:fit_wear/core/services/share_service.dart' as _i14;
import 'package:fit_wear/core/services/url_opener.dart' as _i995;
import 'package:fit_wear/core/storage/key_value_store.dart' as _i878;
import 'package:fit_wear/core/storage/secure_store.dart' as _i258;
import 'package:fit_wear/features/auth/data/repositories/auth_repository_impl.dart'
    as _i261;
import 'package:fit_wear/features/auth/data/services/auth_api_service.dart'
    as _i866;
import 'package:fit_wear/features/auth/data/services/social_sign_in_service.dart'
    as _i1027;
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart'
    as _i106;
import 'package:fit_wear/features/auth/ui/view_models/complete_profile_view_model.dart'
    as _i630;
import 'package:fit_wear/features/auth/ui/view_models/email_auth_view_model.dart'
    as _i330;
import 'package:fit_wear/features/auth/ui/view_models/forgot_password_view_model.dart'
    as _i179;
import 'package:fit_wear/features/auth/ui/view_models/sign_in_hub_view_model.dart'
    as _i462;
import 'package:fit_wear/features/catalog/data/repositories/catalog_repository_impl.dart'
    as _i1004;
import 'package:fit_wear/features/catalog/data/services/catalog_api_service.dart'
    as _i639;
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart'
    as _i640;
import 'package:fit_wear/features/chat/data/repositories/chat_repository_impl.dart'
    as _i1065;
import 'package:fit_wear/features/chat/data/services/chat_api_service.dart'
    as _i75;
import 'package:fit_wear/features/chat/domain/repositories/chat_repository.dart'
    as _i299;
import 'package:fit_wear/features/chat/ui/view_models/inbox_view_models.dart'
    as _i464;
import 'package:fit_wear/features/deals/data/repositories/deals_repository_impl.dart'
    as _i988;
import 'package:fit_wear/features/deals/data/services/deals_api_service.dart'
    as _i546;
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart'
    as _i880;
import 'package:fit_wear/features/discovery/data/repositories/discovery_repository_impl.dart'
    as _i1014;
import 'package:fit_wear/features/discovery/data/repositories/search_area_repository_impl.dart'
    as _i916;
import 'package:fit_wear/features/discovery/data/services/discovery_api_service.dart'
    as _i770;
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart'
    as _i873;
import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart'
    as _i874;
import 'package:fit_wear/features/discovery/ui/view_models/favorite_hearts_view_model.dart'
    as _i317;
import 'package:fit_wear/features/listing/data/repositories/listing_repository_impl.dart'
    as _i1016;
import 'package:fit_wear/features/listing/data/services/listing_api_service.dart'
    as _i544;
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart'
    as _i102;
import 'package:fit_wear/features/location/data/repositories/location_repository_impl.dart'
    as _i593;
import 'package:fit_wear/features/location/data/services/device_location_service.dart'
    as _i374;
import 'package:fit_wear/features/location/data/services/places_api_service.dart'
    as _i478;
import 'package:fit_wear/features/location/domain/repositories/location_repository.dart'
    as _i147;
import 'package:fit_wear/features/onboarding/data/repositories/app_config_repository_impl.dart'
    as _i409;
import 'package:fit_wear/features/onboarding/data/repositories/onboarding_repository_impl.dart'
    as _i793;
import 'package:fit_wear/features/onboarding/data/services/config_api_service.dart'
    as _i1;
import 'package:fit_wear/features/onboarding/domain/repositories/app_config_repository.dart'
    as _i708;
import 'package:fit_wear/features/onboarding/domain/repositories/onboarding_repository.dart'
    as _i36;
import 'package:fit_wear/features/onboarding/ui/view_models/city_picker_view_model.dart'
    as _i569;
import 'package:fit_wear/features/onboarding/ui/view_models/intro_view_model.dart'
    as _i40;
import 'package:fit_wear/features/onboarding/ui/view_models/location_permission_view_model.dart'
    as _i842;
import 'package:fit_wear/features/profile/data/repositories/profile_repository_impl.dart'
    as _i64;
import 'package:fit_wear/features/profile/data/services/profile_api_service.dart'
    as _i482;
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart'
    as _i124;
import 'package:fit_wear/features/profile/ui/view_models/addresses_view_model.dart'
    as _i172;
import 'package:fit_wear/features/profile/ui/view_models/delete_account_view_model.dart'
    as _i713;
import 'package:fit_wear/features/profile/ui/view_models/edit_profile_view_model.dart'
    as _i847;
import 'package:fit_wear/features/profile/ui/view_models/my_sizes_view_model.dart'
    as _i516;
import 'package:fit_wear/features/safety/safety.dart' as _i952;
import 'package:fit_wear/features/settings/data/repositories/settings_repository_impl.dart'
    as _i625;
import 'package:fit_wear/features/settings/domain/repositories/settings_repository.dart'
    as _i886;
import 'package:fit_wear/features/wallet/data/wallet_repository.dart' as _i967;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i895.Connectivity>(() => registerModule.connectivity);
    gh.lazySingleton<_i162.SingleFlight>(() => registerModule.singleFlight);
    gh.lazySingleton<_i685.WebSocketConnector>(
      () => _i685.WebSocketConnector(),
    );
    gh.lazySingleton<_i257.CurrentLocale>(() => _i257.CurrentLocale());
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.refreshDio(
        gh<_i529.AppEnvironment>(),
        gh<_i257.CurrentLocale>(),
      ),
      instanceName: 'refreshDio',
    );
    gh.lazySingleton<_i258.SecureStore>(
      () => _i258.FlutterSecureStore(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i995.UrlOpener>(() => _i995.UrlLauncherOpener());
    gh.lazySingleton<_i374.DeviceLocationService>(
      () => _i374.GeolocatorLocationService(),
    );
    gh.lazySingleton<_i1027.SocialSignInService>(
      () => _i1027.PlatformSocialSignInService(),
    );
    gh.lazySingleton<_i125.ImagePickerService>(
      () => _i125.ImagePickerPackageService(),
    );
    gh.lazySingleton<_i196.AppInfoService>(() => _i196.PackageInfoService());
    gh.lazySingleton<_i14.ShareService>(() => _i14.SharePlusService());
    gh.lazySingleton<_i264.TokenStore>(
      () => _i264.TokenStore(gh<_i258.SecureStore>()),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i878.KeyValueStore>(
      () => _i878.SharedPreferencesStore(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i355.ConnectivityService>(
      () => _i355.ConnectivityPlusService(gh<_i895.Connectivity>()),
    );
    gh.lazySingleton<_i1010.TokenRefresher>(
      () => _i1010.TokenRefresher(
        gh<_i361.Dio>(instanceName: 'refreshDio'),
        gh<_i264.TokenStore>(),
        gh<_i162.SingleFlight>(),
      ),
    );
    gh.lazySingleton<_i145.ErrorMapper>(
      () => _i145.ErrorMapper(gh<_i598.CrashReporter>()),
    );
    gh.lazySingleton<_i102.ListingDraftStore>(
      () => _i1016.ListingDraftStoreImpl(gh<_i878.KeyValueStore>()),
    );
    gh.lazySingleton<_i36.OnboardingRepository>(
      () => _i793.OnboardingRepositoryImpl(gh<_i878.KeyValueStore>()),
    );
    gh.lazySingleton<_i873.RecentSearchesStore>(
      () => _i1014.RecentSearchesStoreImpl(gh<_i878.KeyValueStore>()),
    );
    gh.lazySingleton<_i886.SettingsRepository>(
      () => _i625.SettingsRepositoryImpl(gh<_i878.KeyValueStore>()),
    );
    gh.lazySingleton<_i874.SearchAreaRepository>(
      () => _i916.SearchAreaRepositoryImpl(
        gh<_i374.DeviceLocationService>(),
        gh<_i36.OnboardingRepository>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.dio(
        gh<_i529.AppEnvironment>(),
        gh<_i257.CurrentLocale>(),
        gh<_i264.TokenStore>(),
        gh<_i1010.TokenRefresher>(),
      ),
    );
    gh.lazySingleton<_i202.ApiClient>(
      () => registerModule.apiClient(
        gh<_i361.Dio>(),
        gh<_i162.SingleFlight>(),
        gh<_i355.ConnectivityService>(),
      ),
    );
    gh.lazySingleton<_i952.SafetyRepository>(
      () => _i952.SafetyRepositoryImpl(
        gh<_i202.ApiClient>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.lazySingleton<_i685.RealtimeAuthorizer>(
      () => _i685.RealtimeAuthorizer(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i967.WalletRepository>(
      () => _i967.WalletRepositoryImpl(
        gh<_i202.ApiClient>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.factory<_i842.LocationPermissionViewModel>(
      () => _i842.LocationPermissionViewModel(
        gh<_i374.DeviceLocationService>(),
        gh<_i36.OnboardingRepository>(),
      ),
    );
    gh.lazySingleton<_i866.AuthApiService>(
      () => _i866.AuthApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i639.CatalogApiService>(
      () => _i639.CatalogApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i75.ChatApiService>(
      () => _i75.ChatApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i546.DealsApiService>(
      () => _i546.DealsApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i770.DiscoveryApiService>(
      () => _i770.DiscoveryApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i544.ListingApiService>(
      () => _i544.ListingApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i478.PlacesApiService>(
      () => _i478.PlacesApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i1.ConfigApiService>(
      () => _i1.ConfigApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i482.ProfileApiService>(
      () => _i482.ProfileApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i106.AuthRepository>(
      () => _i261.AuthRepositoryImpl(
        gh<_i866.AuthApiService>(),
        gh<_i1027.SocialSignInService>(),
        gh<_i264.TokenStore>(),
        gh<_i258.SecureStore>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.factory<_i330.EmailAuthViewModel>(
      () => _i330.EmailAuthViewModel(gh<_i106.AuthRepository>()),
    );
    gh.factory<_i179.ForgotPasswordViewModel>(
      () => _i179.ForgotPasswordViewModel(gh<_i106.AuthRepository>()),
    );
    gh.factory<_i462.SignInHubViewModel>(
      () => _i462.SignInHubViewModel(gh<_i106.AuthRepository>()),
    );
    gh.lazySingleton<_i708.AppConfigRepository>(
      () => _i409.AppConfigRepositoryImpl(
        gh<_i1.ConfigApiService>(),
        gh<_i878.KeyValueStore>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.lazySingleton<_i102.ListingRepository>(
      () => _i1016.ListingRepositoryImpl(
        gh<_i544.ListingApiService>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.lazySingleton<_i299.NotificationsRepository>(
      () => _i1065.NotificationsRepositoryImpl(
        gh<_i75.ChatApiService>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.lazySingleton<_i685.RealtimeClient>(
      () => _i685.PusherRealtimeClient(
        gh<_i708.AppConfigRepository>(),
        gh<_i685.RealtimeAuthorizer>(),
        gh<_i685.WebSocketConnector>(),
        gh<_i106.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i880.DealsRepository>(
      () => _i988.DealsRepositoryImpl(
        gh<_i546.DealsApiService>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.lazySingleton<_i873.FavoritesRepository>(
      () => _i1014.FavoritesRepositoryImpl(
        gh<_i770.DiscoveryApiService>(),
        gh<_i145.ErrorMapper>(),
        gh<_i106.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i147.LocationRepository>(
      () => _i593.LocationRepositoryImpl(
        gh<_i478.PlacesApiService>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.lazySingleton<_i299.ChatRepository>(
      () => _i1065.ChatRepositoryImpl(
        gh<_i75.ChatApiService>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.lazySingleton<_i640.CatalogRepository>(
      () => _i1004.CatalogRepositoryImpl(
        gh<_i639.CatalogApiService>(),
        gh<_i257.CurrentLocale>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.lazySingleton<_i124.ProfileRepository>(
      () => _i64.ProfileRepositoryImpl(
        gh<_i482.ProfileApiService>(),
        gh<_i106.AuthRepository>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.factory<_i569.CityPickerViewModel>(
      () => _i569.CityPickerViewModel(
        gh<_i640.CatalogRepository>(),
        gh<_i36.OnboardingRepository>(),
      ),
    );
    gh.factory<_i630.CompleteProfileViewModel>(
      () => _i630.CompleteProfileViewModel(gh<_i124.ProfileRepository>()),
    );
    gh.factory<_i172.AddressesViewModel>(
      () => _i172.AddressesViewModel(gh<_i124.ProfileRepository>()),
    );
    gh.factory<_i847.EditProfileViewModel>(
      () => _i847.EditProfileViewModel(
        gh<_i124.ProfileRepository>(),
        gh<_i640.CatalogRepository>(),
        gh<_i125.ImagePickerService>(),
        gh<_i106.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i317.FavoriteHeartsViewModel>(
      () => _i317.FavoriteHeartsViewModel(
        gh<_i873.FavoritesRepository>(),
        gh<_i106.AuthRepository>(),
      ),
    );
    gh.factory<_i40.IntroViewModel>(
      () => _i40.IntroViewModel(
        gh<_i708.AppConfigRepository>(),
        gh<_i106.AuthRepository>(),
        gh<_i36.OnboardingRepository>(),
        gh<_i196.AppInfoService>(),
      ),
    );
    gh.lazySingleton<_i873.DiscoveryRepository>(
      () => _i1014.DiscoveryRepositoryImpl(
        gh<_i770.DiscoveryApiService>(),
        gh<_i873.FavoritesRepository>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.factory<_i516.MySizesViewModel>(
      () => _i516.MySizesViewModel(
        gh<_i640.CatalogRepository>(),
        gh<_i124.ProfileRepository>(),
      ),
    );
    gh.lazySingleton<_i464.BadgesViewModel>(
      () => _i464.BadgesViewModel(
        gh<_i299.ChatRepository>(),
        gh<_i299.NotificationsRepository>(),
        gh<_i685.RealtimeClient>(),
        gh<_i106.AuthRepository>(),
      ),
    );
    gh.factory<_i713.DeleteAccountViewModel>(
      () => _i713.DeleteAccountViewModel(
        gh<_i124.ProfileRepository>(),
        gh<_i106.AuthRepository>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i787.RegisterModule {}
