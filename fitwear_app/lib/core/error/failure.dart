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

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

final class ServerFailure extends Failure {
  const ServerFailure({super.message, this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message});
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({super.message, this.code});

  /// Server error code, e.g. `account_blocked`.
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message});
}

final class ConflictFailure extends Failure {
  const ConflictFailure({super.message});
}

final class ValidationFailure extends Failure {
  const ValidationFailure({super.message, this.fieldErrors = const {}});

  /// Field name -> messages, straight from Laravel's `errors` map.
  final Map<String, List<String>> fieldErrors;

  String? firstErrorFor(String field) => fieldErrors[field]?.firstOrNull;

  @override
  List<Object?> get props => [message, fieldErrors];
}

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

final class CancelledFailure extends Failure {
  const CancelledFailure();
}

final class CacheFailure extends Failure {
  const CacheFailure();
}

final class UnknownFailure extends Failure {
  const UnknownFailure({super.message});
}
