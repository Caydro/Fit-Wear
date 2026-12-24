import 'package:fit_wear/core/error/failure.dart';

/// Outcome of a repository call: [Ok] with a value or [Err] with a [Failure].
sealed class Result<T> {
  const Result();

  bool get isOk => this is Ok<T>;

  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Err() => null,
  };

  Failure? get failureOrNull => switch (this) {
    Ok() => null,
    Err(:final failure) => failure,
  };
}

/// It worked; [value] is the answer.
final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

/// It didn't; [failure] says why.
final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
