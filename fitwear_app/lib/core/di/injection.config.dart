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
import 'package:fit_wear/core/services/app_info_service.dart' as _i196;
import 'package:fit_wear/core/services/connectivity_service.dart' as _i355;
import 'package:fit_wear/core/services/crash_reporter.dart' as _i598;
import 'package:fit_wear/core/services/current_locale.dart' as _i257;
import 'package:fit_wear/core/services/url_opener.dart' as _i995;
import 'package:fit_wear/core/storage/key_value_store.dart' as _i878;
import 'package:fit_wear/core/storage/secure_store.dart' as _i258;
import 'package:fit_wear/features/onboarding/data/repositories/app_config_repository_impl.dart'
    as _i409;
import 'package:fit_wear/features/onboarding/data/services/config_api_service.dart'
    as _i1;
import 'package:fit_wear/features/onboarding/domain/repositories/app_config_repository.dart'
    as _i708;
import 'package:fit_wear/features/onboarding/ui/view_models/intro_view_model.dart'
    as _i40;
import 'package:fit_wear/features/settings/data/repositories/settings_repository_impl.dart'
    as _i625;
import 'package:fit_wear/features/settings/domain/repositories/settings_repository.dart'
    as _i886;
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
    gh.lazySingleton<_i196.AppInfoService>(() => _i196.PackageInfoService());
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
    gh.lazySingleton<_i886.SettingsRepository>(
      () => _i625.SettingsRepositoryImpl(gh<_i878.KeyValueStore>()),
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
    gh.lazySingleton<_i1.ConfigApiService>(
      () => _i1.ConfigApiService(gh<_i202.ApiClient>()),
    );
    gh.lazySingleton<_i708.AppConfigRepository>(
      () => _i409.AppConfigRepositoryImpl(
        gh<_i1.ConfigApiService>(),
        gh<_i878.KeyValueStore>(),
        gh<_i145.ErrorMapper>(),
      ),
    );
    gh.factory<_i40.IntroViewModel>(
      () => _i40.IntroViewModel(
        gh<_i708.AppConfigRepository>(),
        gh<_i264.TokenStore>(),
        gh<_i196.AppInfoService>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i787.RegisterModule {}
