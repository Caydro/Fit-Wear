import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:fit_wear/core/auth/token_refresher.dart';
import 'package:fit_wear/core/auth/token_store.dart';
import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/config/app_flavor.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:fit_wear/core/network/interceptors/auth_interceptor.dart';
import 'package:fit_wear/core/network/interceptors/locale_interceptor.dart';
import 'package:fit_wear/core/network/interceptors/logging_interceptor.dart';
import 'package:fit_wear/core/network/interceptors/retry_interceptor.dart';
import 'package:fit_wear/core/network/resilience/circuit_breaker.dart';
import 'package:fit_wear/core/network/resilience/concurrency_limiter.dart';
import 'package:fit_wear/core/network/resilience/retry_policy.dart';
import 'package:fit_wear/core/network/resilience/single_flight.dart';
import 'package:fit_wear/core/services/connectivity_service.dart';
import 'package:fit_wear/core/services/current_locale.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Third-party objects and hand-wired network pieces.
@module
abstract class RegisterModule {
  @preResolve
  Future<SharedPreferences> get sharedPreferences => SharedPreferences.getInstance();

  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @lazySingleton
  Connectivity get connectivity => Connectivity();

  @lazySingleton
  SingleFlight get singleFlight => SingleFlight();

  /// Bare client for the refresh call: no auth interceptor, so a failing
  /// refresh can never trigger another refresh.
  @Named('refreshDio')
  @lazySingleton
  Dio refreshDio(AppEnvironment env, CurrentLocale locale) =>
      _baseDio(env)..interceptors.add(LocaleInterceptor(() => locale.languageCode));

  @lazySingleton
  Dio dio(
    AppEnvironment env,
    CurrentLocale locale,
    TokenStore tokenStore,
    TokenRefresher refresher,
  ) {
    final dio = _baseDio(env);
    dio.interceptors.addAll([
      LocaleInterceptor(() => locale.languageCode),
      AuthInterceptor(tokenStore: tokenStore, refresher: refresher, dio: dio),
      RetryInterceptor(
        dio: dio,
        policy: RetryPolicy(
          maxAttempts: NetworkConfig.maxRetryAttempts,
          baseDelay: NetworkConfig.retryBaseDelay,
          maxDelay: NetworkConfig.retryMaxDelay,
        ),
      ),
      if (kDebugMode) RedactingLogInterceptor(),
    ]);
    return dio;
  }

  @lazySingleton
  ApiClient apiClient(Dio dio, SingleFlight singleFlight, ConnectivityService connectivity) =>
      ApiClient(
        dio: dio,
        singleFlight: singleFlight,
        connectivity: connectivity,
        limiter: ConcurrencyLimiter(NetworkConfig.maxConcurrentRequests),
        circuitBreaker: CircuitBreaker(
          failureThreshold: NetworkConfig.circuitFailureThreshold,
          cooldown: NetworkConfig.circuitCooldown,
        ),
      );

  static Dio _baseDio(AppEnvironment env) => Dio(
    BaseOptions(
      baseUrl: env.apiBaseUrl,
      connectTimeout: NetworkConfig.connectTimeout,
      sendTimeout: NetworkConfig.sendTimeout,
      receiveTimeout: NetworkConfig.receiveTimeout,
    ),
  );
}
