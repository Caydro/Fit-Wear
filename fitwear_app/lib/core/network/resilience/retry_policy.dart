import 'dart:math';

/// Exponential backoff with jitter: base, 2x base, 4x base... capped at [maxDelay].
class RetryPolicy {
  RetryPolicy({
    required this.maxAttempts,
    required this.baseDelay,
    required this.maxDelay,
    Random? random,
  }) : _random = random ?? Random();

  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;
  final Random _random;

  bool canRetry(int attemptsSoFar) => attemptsSoFar < maxAttempts;

  /// Delay before retry number [attempt] (1-based). Up to 20% jitter is added
  /// so many clients don't retry in lockstep.
  Duration delayFor(int attempt) {
    final exponential = baseDelay.inMilliseconds * pow(2, attempt - 1);
    final capped = min(exponential.toInt(), maxDelay.inMilliseconds);
    final jitter = (_random.nextDouble() * 0.2 * capped).round();
    return Duration(milliseconds: min(capped + jitter, maxDelay.inMilliseconds));
  }
}
