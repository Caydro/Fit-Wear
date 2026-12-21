/// Every tunable number in the app. Widgets and classes read from here; no
/// magic numbers elsewhere.
abstract final class NetworkConfig {
  static const connectTimeout = Duration(seconds: 10);
  static const sendTimeout = Duration(seconds: 20);
  static const receiveTimeout = Duration(seconds: 20);

  /// Retries for idempotent requests (GET/HEAD/PUT/DELETE or with an
  /// Idempotency-Key). Backoff: 300 ms, 600 ms, 1.2 s, plus jitter.
  static const maxRetryAttempts = 3;
  static const retryBaseDelay = Duration(milliseconds: 300);
  static const retryMaxDelay = Duration(seconds: 5);

  /// Longest Retry-After (from a 429) the client will wait before retrying.
  static const maxRetryAfter = Duration(seconds: 10);

  static const maxConcurrentRequests = 5;

  static const circuitFailureThreshold = 5;
  static const circuitCooldown = Duration(seconds: 30);
}

abstract final class UiConfig {
  static const searchDebounce = Duration(milliseconds: 400);
  static const pageSize = 20;
}

abstract final class StartupConfig {
  /// Cached /config is used when the network fails, up to this age.
  static const configCacheMaxAge = Duration(days: 7);
}
