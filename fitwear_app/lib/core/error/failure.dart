import 'package:equatable/equatable.dart';

/// Every error that reaches a ViewModel is one of these. Raw exceptions stop
/// at the repository.
sealed class Failure extends Equatable {
  const Failure({this.message});

  /// Server-provided, already localized message when there is one.
  final String? message;

  @override
  List<Object?> get props => [message];
}

/// No connection, or the server could not be reached.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// The server took too long to answer.
final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

/// The server had a problem of its own (5xx).
final class ServerFailure extends Failure {
  const ServerFailure({super.message, this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Not signed in, or the session ended (401).
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message});
}

/// Signed in, but not allowed to do this (403). [code] says why, e.g. a missing phone check.
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({super.message, this.code});

  /// Server error code, e.g. `account_blocked`.
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// It doesn't exist, or belongs to someone else (404).
final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message});
}

/// Something changed in the meantime, so the action no longer applies (409).
final class ConflictFailure extends Failure {
  const ConflictFailure({super.message});
}

/// The server refused some fields (422); [fieldErrors] holds the messages per field.
final class ValidationFailure extends Failure {
  const ValidationFailure({super.message, this.fieldErrors = const {}});

  /// Field name -> messages, straight from Laravel's `errors` map.
  final Map<String, List<String>> fieldErrors;

  String? firstErrorFor(String field) => fieldErrors[field]?.firstOrNull;

  @override
  List<Object?> get props => [message, fieldErrors];
}

/// Too many tries (429); [retryAfter] says how long to wait.
final class RateLimitedFailure extends Failure {
  const RateLimitedFailure({super.message, this.retryAfter});

  final Duration? retryAfter;

  @override
  List<Object?> get props => [message, retryAfter];
}

/// The circuit breaker is open: the service failed repeatedly, so requests
/// fail fast for a short cooldown.
final class CircuitOpenFailure extends Failure {
  const CircuitOpenFailure();
}

/// The request was dropped on purpose, e.g. by a newer search. Never shown.
final class CancelledFailure extends Failure {
  const CancelledFailure();
}

/// Reading or writing on the phone failed.
final class CacheFailure extends Failure {
  const CacheFailure();
}

/// Anything unexpected. Reported to the crash reporter.
final class UnknownFailure extends Failure {
  const UnknownFailure({super.message});
}
