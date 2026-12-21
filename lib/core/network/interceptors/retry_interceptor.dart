import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/network/resilience/retry_policy.dart';

/// Retries transient failures of idempotent requests only.
///
/// Retried: timeouts, connection errors, 502/503/504, and 429 (honouring
/// Retry-After). Never retried: other 4xx, or a POST/PATCH without an
/// Idempotency-Key, because repeating it could create duplicates.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this._dio,
    required this._policy,
    Future<void> Function(Duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  static const _attemptKey = 'retry_attempt';
  static const _idempotentMethods = {'GET', 'HEAD', 'PUT', 'DELETE', 'OPTIONS'};

  final Dio _dio;
  final RetryPolicy _policy;
  final Future<void> Function(Duration) _wait;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;

    if (!_isIdempotent(options) || !_isRetryable(err) || !_policy.canRetry(attempt)) {
      return handler.next(err);
    }

    final retryAfter = _retryAfter(err);
    if (retryAfter != null && retryAfter > NetworkConfig.maxRetryAfter) {
      return handler.next(err);
    }

    await _wait(retryAfter ?? _policy.delayFor(attempt + 1));
    if (options.cancelToken?.isCancelled ?? false) return handler.next(err);

    options.extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _isIdempotent(RequestOptions options) =>
      _idempotentMethods.contains(options.method.toUpperCase()) ||
      options.headers.containsKey('Idempotency-Key');

  bool _isRetryable(DioException err) => switch (err.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => true,
    DioExceptionType.badResponse => const {429, 502, 503, 504}.contains(err.response?.statusCode),
    _ => false,
  };

  Duration? _retryAfter(DioException err) {
    final header = err.response?.headers.value('retry-after');
    final seconds = header == null ? null : int.tryParse(header);
    return seconds == null ? null : Duration(seconds: seconds);
  }
}
