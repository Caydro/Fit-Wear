import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/network/resilience/circuit_breaker.dart';
import 'package:fit_wear/core/services/crash_reporter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingReporter implements CrashReporter {
  final errors = <Object>[];

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? context,
  }) async => errors.add(error);

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {}
}

DioException _response(
  int status, [
  Map<String, dynamic> body = const {},
  Map<String, List<String>> headers = const {},
]) {
  final options = RequestOptions(path: '/x');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: body,
      headers: Headers.fromMap(headers),
    ),
  );
}

void main() {
  late _RecordingReporter reporter;
  late ErrorMapper mapper;

  setUp(() {
    reporter = _RecordingReporter();
    mapper = ErrorMapper(reporter);
  });

  test('maps transport errors', () {
    final options = RequestOptions(path: '/x');
    expect(
      mapper.map(DioException.connectionTimeout(timeout: Duration.zero, requestOptions: options)),
      isA<TimeoutFailure>(),
    );
    expect(
      mapper.map(DioException.connectionError(requestOptions: options, reason: 'x')),
      isA<NetworkFailure>(),
    );
    expect(
      mapper.map(DioException.requestCancelled(requestOptions: options, reason: 'x')),
      isA<CancelledFailure>(),
    );
    expect(mapper.map(const CircuitOpenException()), isA<CircuitOpenFailure>());
  });

  test('maps Laravel status codes with their messages', () {
    expect(mapper.map(_response(401)), isA<UnauthorizedFailure>());
    expect(
      mapper.map(_response(403, {'message': 'Suspended', 'code': 'account_blocked'})),
      const ForbiddenFailure(message: 'Suspended', code: 'account_blocked'),
    );
    expect(mapper.map(_response(404)), isA<NotFoundFailure>());
    expect(mapper.map(_response(409)), isA<ConflictFailure>());
    expect(mapper.map(_response(503)), isA<ServerFailure>());
  });

  test('422 keeps the field errors so they show under the right field', () {
    final failure = mapper.map(
      _response(422, {
        'message': 'Please check the highlighted fields.',
        'errors': {
          'email': ['The email has already been taken.'],
        },
      }),
    );

    expect(failure, isA<ValidationFailure>());
    expect(
      (failure as ValidationFailure).firstErrorFor('email'),
      'The email has already been taken.',
    );
  });

  test('429 carries Retry-After', () {
    final failure = mapper.map(
      _response(429, const {}, {
        'retry-after': ['42'],
      }),
    );
    expect(failure, const RateLimitedFailure(retryAfter: Duration(seconds: 42)));
  });

  test('unexpected errors become UnknownFailure and are reported', () {
    expect(mapper.map(const FormatException('bad json')), isA<UnknownFailure>());
    expect(reporter.errors, hasLength(1));
  });
}
