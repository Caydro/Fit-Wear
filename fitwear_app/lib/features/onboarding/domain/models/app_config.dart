import 'package:equatable/equatable.dart';

/// Server-driven settings loaded at startup from `GET /config`.
class AppConfig extends Equatable {
  const AppConfig({
    required this.currencyCode,
    required this.currencyMinorUnit,
    required this.minimumVersions,
    required this.latestVersions,
    required this.storeUrls,
    required this.maintenance,
    required this.featureFlags,
    required this.fees,
    required this.maxPhotos,
    required this.titleMinLength,
    required this.titleMaxLength,
    required this.descriptionMaxLength,
    required this.pageSize,
    required this.distanceOptionsKm,
    this.paymentsEnabled = false,
    this.realtime,
  });

  final String currencyCode;
  final int currencyMinorUnit;

  /// Keyed by platform: `android`, `ios`.
  final Map<String, String> minimumVersions;
  final Map<String, String> latestVersions;
  final Map<String, String?> storeUrls;
  final bool maintenance;
  final Map<String, bool> featureFlags;

  /// Fee values for previews only (basis points / minor units). The server
  /// always recalculates money.
  final Map<String, int> fees;
  final int maxPhotos;
  final int titleMinLength;
  final int titleMaxLength;
  final int descriptionMaxLength;
  final int pageSize;
  final List<int> distanceOptionsKm;

  /// Paying in the app (escrow) is switched on by the server once the gateway is live.
  final bool paymentsEnabled;

  /// Realtime chat server; null when the server has none configured.
  final RealtimeConfig? realtime;

  bool isEnabled(String flag) => featureFlags[flag] ?? false;

  @override
  List<Object?> get props => [
    currencyCode,
    currencyMinorUnit,
    minimumVersions,
    latestVersions,
    storeUrls,
    maintenance,
    featureFlags,
    fees,
    maxPhotos,
    titleMinLength,
    titleMaxLength,
    descriptionMaxLength,
    pageSize,
    distanceOptionsKm,
    paymentsEnabled,
    realtime,
  ];
}

/// Public Reverb (Pusher protocol) connection details. The secret stays on the server.
class RealtimeConfig extends Equatable {
  const RealtimeConfig({
    required this.key,
    required this.host,
    required this.port,
    required this.secure,
  });

  final String key;
  final String host;
  final int port;
  final bool secure;

  Uri get socketUri => Uri(
    scheme: secure ? 'wss' : 'ws',
    host: host,
    port: port,
    path: '/app/$key',
    queryParameters: const {'protocol': '7', 'client': 'fitwear', 'version': '1.0'},
  );

  @override
  List<Object?> get props => [key, host, port, secure];
}
