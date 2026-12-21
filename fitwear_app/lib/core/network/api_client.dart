import 'package:dio/dio.dart';
import 'package:fit_wear/core/network/api_response.dart';
import 'package:fit_wear/core/network/interceptors/auth_interceptor.dart';
import 'package:fit_wear/core/network/resilience/circuit_breaker.dart';
import 'package:fit_wear/core/network/resilience/concurrency_limiter.dart';
import 'package:fit_wear/core/network/resilience/single_flight.dart';
import 'package:fit_wear/core/services/connectivity_service.dart';

/// The only door to the API. Services call it; nothing else uses Dio.
///
/// Order of protection for every request:
/// 1. offline check: no network interface means fail fast (NetworkFailure)
/// 2. circuit breaker: fail fast while the API is known to be down
/// 3. single-flight: identical GETs in flight share one request
/// 4. concurrency limiter: at most N requests on the wire
/// 5. Dio interceptors: locale -> auth (+ one shared refresh on 401) -> retry
///    (idempotent only, backoff + jitter) -> debug logging
class ApiClient {
  ApiClient({
    required this._dio,
    required CircuitBreaker circuitBreaker,
    required this._singleFlight,
    required this._limiter,
    required this._connectivity,
  }) : _breaker = circuitBreaker;

  final Dio _dio;
  final CircuitBreaker _breaker;
  final SingleFlight _singleFlight;
  final ConcurrencyLimiter _limiter;
  final ConnectivityService _connectivity;

  Future<ApiResponse> get(
    String path, {
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) {
    final key = 'GET $path ${_canonicalQuery(query)}';
    // The shared request carries no CancelToken: one caller leaving must not
    // cancel it for the others. Each caller can still stop waiting.
    final shared = _singleFlight.run(
      key,
      () => _send(
        () => _dio.get<Object?>(
          path,
          queryParameters: query,
          options: _options(authenticated: authenticated),
        ),
      ),
    );
    if (cancelToken == null) return shared;
    return Future.any([shared, cancelToken.whenCancel.then<ApiResponse>((error) => throw error)]);
  }

  Future<ApiResponse> post(
    String path, {
    Object? data,
    String? idempotencyKey,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) => _send(
    () => _dio.post<Object?>(
      path,
      data: data,
      cancelToken: cancelToken,
      options: _options(authenticated: authenticated, idempotencyKey: idempotencyKey),
    ),
  );

  /// Multipart upload with progress (0..1). Never retried automatically: the
  /// caller shows a retry button instead.
  Future<ApiResponse> upload(
    String path, {
    required FormData data,
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.post<Object?>(
      path,
      data: data,
      cancelToken: cancelToken,
      options: _options(),
      onSendProgress: onProgress == null
          ? null
          : (sent, total) {
              if (total > 0) onProgress(sent / total);
            },
    ),
  );

  Future<ApiResponse> put(String path, {Object? data, CancelToken? cancelToken}) => _send(
    () => _dio.put<Object?>(path, data: data, cancelToken: cancelToken, options: _options()),
  );

  Future<ApiResponse> patch(
    String path, {
    Object? data,
    String? idempotencyKey,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.patch<Object?>(
      path,
      data: data,
      cancelToken: cancelToken,
      options: _options(idempotencyKey: idempotencyKey),
    ),
  );

  Future<ApiResponse> delete(String path, {Object? data, CancelToken? cancelToken}) => _send(
    () => _dio.delete<Object?>(path, data: data, cancelToken: cancelToken, options: _options()),
  );

  /// POST to an endpoint that answers without the usual envelope (realtime channel auth).
  Future<Map<String, dynamic>> postRaw(String path, {Object? data}) async {
    final body = await _raw(() => _dio.post<Object?>(path, data: data, options: _options()));
    if (body is! Map<String, dynamic>) throw const FormatException('Unexpected response');
    return body;
  }

  Future<ApiResponse> _send(Future<Response<Object?>> Function() request) async =>
      ApiResponse.fromEnvelope(await _raw(request));

  Future<Object?> _raw(Future<Response<Object?>> Function() request) async {
    if (!_connectivity.hasNetwork && !await _connectivity.checkNow()) {
      throw DioException.connectionError(
        requestOptions: RequestOptions(),
        reason: 'No network connection',
      );
    }
    final response = await _breaker(() => _limiter.run(request), isFailure: _countsAgainstCircuit);
    return response.data;
  }

  static Options _options({bool authenticated = true, String? idempotencyKey}) => Options(
    extra: {if (!authenticated) AuthInterceptor.skipAuthKey: true},
    headers: {'Idempotency-Key': ?idempotencyKey},
  );

  /// Only server-side trouble opens the circuit; 4xx answers prove the API is up.
  static bool _countsAgainstCircuit(Object error) {
    if (error is! DioException) return false;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => (error.response?.statusCode ?? 0) >= 500,
      _ => false,
    };
  }

  static String _canonicalQuery(Map<String, dynamic>? query) {
    if (query == null || query.isEmpty) return '';
    final keys = query.keys.toList()..sort();
    return keys.map((key) => '$key=${query[key]}').join('&');
  }
}
