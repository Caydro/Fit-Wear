import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/resilience/circuit_breaker.dart';
import 'package:fit_wear/core/services/crash_reporter.dart';
import 'package:injectable/injectable.dart';

/// Turns any exception from the data layer into a [Failure].
@lazySingleton
class ErrorMapper {
  ErrorMapper(this._crashReporter);

  final CrashReporter _crashReporter;

  Failure map(Object error, [StackTrace? stack]) {
    return switch (error) {
      Failure() => error,
      CircuitOpenException() => const CircuitOpenFailure(),
      DioException() => _fromDio(error),
      _ => _unexpected(error, stack),
    };
  }

  Failure _fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.cancel:
        return const CancelledFailure();
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badCertificate:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      case DioExceptionType.unknown:
        if (error.error is CircuitOpenException) return const CircuitOpenFailure();
        return const NetworkFailure();
    }
  }

  Failure _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode ?? 0;
    final body = response?.data is Map<String, dynamic>
        ? response!.data as Map<String, dynamic>
        : const <String, dynamic>{};
    final message = body['message'] as String?;
    final code = body['code'] as String?;

    return switch (status) {
      401 => UnauthorizedFailure(message: message),
      403 => ForbiddenFailure(message: message, code: code),
      404 => NotFoundFailure(message: message),
      409 => ConflictFailure(message: message),
      422 => ValidationFailure(message: message, fieldErrors: _fieldErrors(body['errors'])),
      429 => RateLimitedFailure(message: message, retryAfter: _retryAfter(response)),
      >= 500 => ServerFailure(statusCode: status),
      _ => ServerFailure(message: message, statusCode: status),
    };
  }

  static Map<String, List<String>> _fieldErrors(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final entry in raw.entries)
        '${entry.key}': [
          for (final message in (entry.value is List ? entry.value as List : const <Object>[]))
            '$message',
        ],
    };
  }

  static Duration? _retryAfter(Response<dynamic>? response) {
    final seconds = int.tryParse(response?.headers.value('retry-after') ?? '');
    return seconds == null ? null : Duration(seconds: seconds);
  }

  Failure _unexpected(Object error, StackTrace? stack) {
    // A parsing bug or contract mismatch: report it, show a generic message.
    unawaited(_crashReporter.recordError(error, stack, context: 'data-layer'));
    return const UnknownFailure();
  }
}

/// Repositories mix this in so every call returns a [Result] and no raw
/// exception reaches a ViewModel.
mixin RepositoryGuard {
  ErrorMapper get errorMapper;

  Future<Result<T>> guard<T>(Future<T> Function() run) async {
    try {
      return Ok(await run());
    } on Object catch (error, stack) {
      return Err(errorMapper.map(error, stack));
    }
  }
}
