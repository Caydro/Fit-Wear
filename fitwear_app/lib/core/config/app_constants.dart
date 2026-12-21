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

  /// Wait after the map stops before asking the server what's under the pin.
  static const mapIdleDebounce = Duration(milliseconds: 500);
  static const pageSize = 20;
}

abstract final class MapConfig {
  /// Fallback map centre (Downtown Cairo) when nothing better is known.
  static const defaultLatitude = 30.0444;
  static const defaultLongitude = 31.2357;
  static const pickerZoom = 15.0;

  /// Starting zoom for the browse map: a few neighbourhoods.
  static const browseZoom = 12.5;
}

abstract final class DiscoveryConfig {
  /// "Nearby" on Home.
  static const nearbyRadiusKm = 25.0;

  /// Choices in the distance filter (km).
  static const radiusOptions = [5, 10, 25, 50];
}

abstract final class StartupConfig {
  /// Cached /config is used when the network fails, up to this age.
  static const configCacheMaxAge = Duration(days: 7);
}

abstract final class LinkConfig {
  /// Public web domain used in shared links (deep links in milestone 9).
  static const webBase = 'https://fitwear.app';
}

abstract final class ListingConfig {
  static const maxPhotos = 10;
  static const autosaveDelay = Duration(milliseconds: 800);
  static const feePreviewDebounce = Duration(milliseconds: 500);
}
