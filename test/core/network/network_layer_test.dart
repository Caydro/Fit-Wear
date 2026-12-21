import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fit_wear/core/auth/auth_tokens.dart';
import 'package:fit_wear/core/auth/token_refresher.dart';
import 'package:fit_wear/core/auth/token_store.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:fit_wear/core/network/interceptors/auth_interceptor.dart';
import 'package:fit_wear/core/network/interceptors/retry_interceptor.dart';
import 'package:fit_wear/core/network/resilience/circuit_breaker.dart';
import 'package:fit_wear/core/network/resilience/concurrency_limiter.dart';
import 'package:fit_wear/core/network/resilience/retry_policy.dart';
import 'package:fit_wear/core/network/resilience/single_flight.dart';
import 'package:fit_wear/core/services/connectivity_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/memory_secure_store.dart';

class _Online implements ConnectivityService {
  _Online({this.online = true});

  bool online;

  @override
  bool get hasNetwork => online;

  @override
  Future<bool> checkNow() async => online;

  @override
  Stream<bool> get onNetworkChanged => const Stream.empty();
}

AuthTokens _tokens(String access, {Duration validFor = const Duration(hours: 1)}) => AuthTokens(
  accessToken: access,
  accessTokenExpiresAt: DateTime.now().add(validFor),
  refreshToken: 'refresh-$access',
);

Map<String, Object?> _refreshBody(String access) => envelope({
  'tokens': {
    'access_token': access,
    'expires_at': DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
    'refresh_token': 'refresh-$access',
  },
});

void main() {
  late TokenStore tokenStore;
  late SingleFlight singleFlight;

  setUp(() {
    tokenStore = TokenStore(MemorySecureStore());
    singleFlight = SingleFlight();
  });

  group('AuthInterceptor', () {
    test('ten parallel 401s trigger exactly one refresh, then all requests replay', () async {
      await tokenStore.save(_tokens('old'));

      var refreshCalls = 0;
      final refreshDio = Dio()
        ..httpClientAdapter = FakeHttpAdapter((options) async {
          refreshCalls++;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return FakeReply(200, _refreshBody('new'));
        });
      final refresher = TokenRefresher(refreshDio, tokenStore, singleFlight);

      final dio = Dio();
      dio
        ..httpClientAdapter = FakeHttpAdapter((options) async {
          final auth = options.headers['Authorization'];
          return auth == 'Bearer new'
              ? FakeReply(200, envelope({'ok': true}))
              : const FakeReply(401, {'success': false, 'message': 'expired'});
        })
        ..interceptors.add(AuthInterceptor(tokenStore: tokenStore, refresher: refresher, dio: dio));

      final responses = await Future.wait([for (var i = 0; i < 10; i++) dio.get<Object?>('/me')]);

      expect(refreshCalls, 1);
      expect(responses.every((r) => r.statusCode == 200), isTrue);
      expect((await tokenStore.read())!.accessToken, 'new');
    });

    test('a rejected refresh ends the session and reports it', () async {
      await tokenStore.save(_tokens('old'));
      final expired = expectLater(tokenStore.onSessionExpired, emits(null));

      final refreshDio = Dio()
        ..httpClientAdapter = FakeHttpAdapter((_) async => const FakeReply(401));
      final refresher = TokenRefresher(refreshDio, tokenStore, singleFlight);
      final dio = Dio();
      dio
        ..httpClientAdapter = FakeHttpAdapter((_) async => const FakeReply(401))
        ..interceptors.add(AuthInterceptor(tokenStore: tokenStore, refresher: refresher, dio: dio));

      await expectLater(dio.get<Object?>('/me'), throwsA(isA<DioException>()));
      await expired;
      expect(await tokenStore.read(), isNull);
    });

    test('a network failure during refresh keeps the session', () async {
      await tokenStore.save(_tokens('old'));
      final refreshDio = Dio()
        ..httpClientAdapter = FakeHttpAdapter((options) async {
          throw DioException.connectionError(requestOptions: options, reason: 'offline');
        });
      final refresher = TokenRefresher(refreshDio, tokenStore, singleFlight);

      expect(await refresher.refresh(), isA<RefreshFailed>());
      expect((await tokenStore.read())!.accessToken, 'old');
    });

    test('refreshes before sending when the access token is about to expire', () async {
      await tokenStore.save(_tokens('old', validFor: const Duration(seconds: 5)));
      final refreshDio = Dio()
        ..httpClientAdapter = FakeHttpAdapter((_) async => FakeReply(200, _refreshBody('new')));
      final refresher = TokenRefresher(refreshDio, tokenStore, singleFlight);
      final adapter = FakeHttpAdapter((_) async => FakeReply(200, envelope(null)));
      final dio = Dio();
      dio
        ..httpClientAdapter = adapter
        ..interceptors.add(AuthInterceptor(tokenStore: tokenStore, refresher: refresher, dio: dio));

      await dio.get<Object?>('/me');
      expect(adapter.requests.single.headers['Authorization'], 'Bearer new');
    });
  });

  group('RetryInterceptor', () {
    Dio retryingDio(FakeHttpAdapter adapter) {
      final dio = Dio()..httpClientAdapter = adapter;
      dio.interceptors.add(
        RetryInterceptor(
          dio: dio,
          policy: RetryPolicy(
            maxAttempts: 3,
            baseDelay: const Duration(milliseconds: 1),
            maxDelay: const Duration(milliseconds: 5),
          ),
          wait: (_) async {},
        ),
      );
      return dio;
    }

    test('retries a GET on 503 until it succeeds', () async {
      var calls = 0;
      final adapter = FakeHttpAdapter(
        (_) async => ++calls < 3 ? const FakeReply(503) : FakeReply(200, envelope(null)),
      );
      final response = await retryingDio(adapter).get<Object?>('/items');
      expect(response.statusCode, 200);
      expect(calls, 3);
    });

    test('never retries a POST without an Idempotency-Key', () async {
      final adapter = FakeHttpAdapter((_) async => const FakeReply(503));
      await expectLater(
        retryingDio(adapter).post<Object?>('/offers'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('retries a POST that carries an Idempotency-Key', () async {
      var calls = 0;
      final adapter = FakeHttpAdapter(
        (_) async => ++calls < 2 ? const FakeReply(502) : FakeReply(201, envelope(null)),
      );
      await retryingDio(adapter)
          .post<Object?>('/offers', options: Options(headers: {'Idempotency-Key': 'abc'}));
      expect(calls, 2);
    });

    test('does not retry validation errors', () async {
      final adapter = FakeHttpAdapter((_) async => const FakeReply(422));
      await expectLater(retryingDio(adapter).get<Object?>('/items'), throwsA(isA<DioException>()));
      expect(adapter.requests, hasLength(1));
    });

    test('gives up after the maximum attempts', () async {
      final adapter = FakeHttpAdapter((_) async => const FakeReply(504));
      await expectLater(retryingDio(adapter).get<Object?>('/items'), throwsA(isA<DioException>()));
      expect(adapter.requests, hasLength(4)); // first try + 3 retries
    });
  });

  group('ApiClient', () {
    ApiClient client(
      FakeHttpAdapter adapter, {
      ConnectivityService? connectivity,
      CircuitBreaker? breaker,
    }) => ApiClient(
      dio: Dio()..httpClientAdapter = adapter,
      circuitBreaker:
          breaker ?? CircuitBreaker(failureThreshold: 3, cooldown: const Duration(seconds: 30)),
      singleFlight: SingleFlight(),
      limiter: ConcurrencyLimiter(4),
      connectivity: connectivity ?? _Online(),
    );

    test('identical GETs in flight share one network call', () async {
      final adapter = FakeHttpAdapter((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return FakeReply(200, envelope({'n': 1}));
      });
      final api = client(adapter);

      final results = await Future.wait([
        api.get('/categories', query: {'b': 2, 'a': 1}),
        api.get('/categories', query: {'a': 1, 'b': 2}),
      ]);

      expect(adapter.requests, hasLength(1));
      expect(results.map((r) => r.dataAsMap['n']), [1, 1]);
    });

    test('one caller cancelling does not cancel the shared request for others', () async {
      final adapter = FakeHttpAdapter((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return FakeReply(200, envelope({'n': 1}));
      });
      final api = client(adapter);
      final token = CancelToken();

      final cancelled = api.get('/feed', cancelToken: token);
      final other = api.get('/feed');
      token.cancel();

      await expectLater(cancelled, throwsA(isA<DioException>()));
      expect((await other).dataAsMap['n'], 1);
    });

    test('fails fast without touching the network when offline', () async {
      final adapter = FakeHttpAdapter((_) async => FakeReply(200, envelope(null)));
      final api = client(adapter, connectivity: _Online(online: false));

      await expectLater(
        api.get('/config'),
        throwsA(
          isA<DioException>().having((e) => e.type, 'type', DioExceptionType.connectionError),
        ),
      );
      expect(adapter.requests, isEmpty);
    });

    test('server errors open the circuit; client errors do not', () async {
      final breaker = CircuitBreaker(failureThreshold: 2, cooldown: const Duration(minutes: 1));
      var status = 422;
      final adapter = FakeHttpAdapter((_) async => FakeReply(status));
      final api = client(adapter, breaker: breaker);

      for (var i = 0; i < 3; i++) {
        await expectLater(api.post('/auth/login'), throwsA(isA<DioException>()));
      }
      expect(breaker.state, CircuitState.closed);

      status = 500;
      for (var i = 0; i < 2; i++) {
        await expectLater(api.post('/auth/login'), throwsA(isA<DioException>()));
      }
      expect(breaker.state, CircuitState.open);
      await expectLater(api.post('/auth/login'), throwsA(isA<CircuitOpenException>()));
    });

    test('an unexpected envelope is a format error', () async {
      final api = client(FakeHttpAdapter((_) async => const FakeReply(200, {'weird': true})));
      await expectLater(api.get('/config'), throwsFormatException);
    });
  });
}
