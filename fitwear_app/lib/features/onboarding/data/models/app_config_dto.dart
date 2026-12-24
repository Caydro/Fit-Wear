import 'package:fit_wear/features/onboarding/domain/models/app_config.dart';
import 'package:json_annotation/json_annotation.dart';

part 'app_config_dto.g.dart';

/// The server's settings for the app, as sent.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class AppConfigDto {
  const AppConfigDto({
    required this.currency,
    required this.appVersion,
    required this.storeUrls,
    required this.maintenance,
    required this.featureFlags,
    required this.fees,
    required this.limits,
    required this.search,
    this.paymentsEnabled = false,
    this.realtime,
  });

  factory AppConfigDto.fromJson(Map<String, dynamic> json) => _$AppConfigDtoFromJson(json);

  final CurrencyDto currency;
  final AppVersionDto appVersion;
  @JsonKey(fromJson: _nullableStringMap)
  final Map<String, String?> storeUrls;
  final bool maintenance;
  @JsonKey(fromJson: _boolMap)
  final Map<String, bool> featureFlags;
  @JsonKey(fromJson: _intMap)
  final Map<String, int> fees;
  final LimitsDto limits;
  final SearchDto search;
  final bool paymentsEnabled;
  @JsonKey(fromJson: _realtime)
  final RealtimeConfig? realtime;

  AppConfig toDomain() => AppConfig(
    currencyCode: currency.code,
    currencyMinorUnit: currency.minorUnit,
    minimumVersions: appVersion.minimum,
    latestVersions: appVersion.latest,
    storeUrls: storeUrls,
    maintenance: maintenance,
    featureFlags: featureFlags,
    fees: fees,
    maxPhotos: limits.listing.maxPhotos,
    titleMinLength: limits.listing.titleMin,
    titleMaxLength: limits.listing.titleMax,
    descriptionMaxLength: limits.listing.descriptionMax,
    pageSize: limits.pageSize,
    distanceOptionsKm: search.distanceOptionsKm,
    paymentsEnabled: paymentsEnabled,
    realtime: realtime,
  );

  static RealtimeConfig? _realtime(Object? json) {
    if (json is! Map) return null;
    final key = json['key'];
    final host = json['host'];
    if (key is! String || key.isEmpty || host is! String || host.isEmpty) return null;
    return RealtimeConfig(
      key: key,
      host: host,
      port: (json['port'] as num?)?.toInt() ?? 443,
      secure: json['scheme'] != 'http',
    );
  }

  // PHP encodes an empty associative array as `[]`, so maps must accept lists too.
  static Map<String, bool> _boolMap(Object? json) =>
      json is Map ? json.map((key, value) => MapEntry('$key', value == true)) : const {};

  static Map<String, int> _intMap(Object? json) =>
      json is Map ? json.map((key, value) => MapEntry('$key', (value as num).toInt())) : const {};

  static Map<String, String?> _nullableStringMap(Object? json) =>
      json is Map ? json.map((key, value) => MapEntry('$key', value as String?)) : const {};
}

/// The currency and its number of decimals.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class CurrencyDto {
  const CurrencyDto({required this.code, required this.minorUnit});

  factory CurrencyDto.fromJson(Map<String, dynamic> json) => _$CurrencyDtoFromJson(json);

  final String code;
  final int minorUnit;
}

/// The oldest version still allowed, and the newest.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class AppVersionDto {
  const AppVersionDto({required this.minimum, required this.latest});

  factory AppVersionDto.fromJson(Map<String, dynamic> json) => _$AppVersionDtoFromJson(json);

  final Map<String, String> minimum;
  final Map<String, String> latest;
}

/// Limits the forms must respect.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class LimitsDto {
  const LimitsDto({required this.listing, required this.pageSize});

  factory LimitsDto.fromJson(Map<String, dynamic> json) => _$LimitsDtoFromJson(json);

  final ListingLimitsDto listing;
  final int pageSize;
}

/// Limits for photos, titles and descriptions.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class ListingLimitsDto {
  const ListingLimitsDto({
    required this.maxPhotos,
    required this.titleMin,
    required this.titleMax,
    required this.descriptionMax,
  });

  factory ListingLimitsDto.fromJson(Map<String, dynamic> json) => _$ListingLimitsDtoFromJson(json);

  final int maxPhotos;
  final int titleMin;
  final int titleMax;
  final int descriptionMax;
}

/// Distances offered in the filters.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class SearchDto {
  const SearchDto({required this.distanceOptionsKm});

  factory SearchDto.fromJson(Map<String, dynamic> json) => _$SearchDtoFromJson(json);

  final List<int> distanceOptionsKm;
}
