// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_config_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppConfigDto _$AppConfigDtoFromJson(Map<String, dynamic> json) => AppConfigDto(
  currency: CurrencyDto.fromJson(json['currency'] as Map<String, dynamic>),
  appVersion: AppVersionDto.fromJson(json['app_version'] as Map<String, dynamic>),
  storeUrls: AppConfigDto._nullableStringMap(json['store_urls']),
  maintenance: json['maintenance'] as bool,
  featureFlags: AppConfigDto._boolMap(json['feature_flags']),
  fees: AppConfigDto._intMap(json['fees']),
  limits: LimitsDto.fromJson(json['limits'] as Map<String, dynamic>),
  search: SearchDto.fromJson(json['search'] as Map<String, dynamic>),
  paymentsEnabled: json['payments_enabled'] as bool? ?? false,
  realtime: AppConfigDto._realtime(json['realtime']),
);

CurrencyDto _$CurrencyDtoFromJson(Map<String, dynamic> json) =>
    CurrencyDto(code: json['code'] as String, minorUnit: (json['minor_unit'] as num).toInt());

AppVersionDto _$AppVersionDtoFromJson(Map<String, dynamic> json) => AppVersionDto(
  minimum: Map<String, String>.from(json['minimum'] as Map),
  latest: Map<String, String>.from(json['latest'] as Map),
);

LimitsDto _$LimitsDtoFromJson(Map<String, dynamic> json) => LimitsDto(
  listing: ListingLimitsDto.fromJson(json['listing'] as Map<String, dynamic>),
  pageSize: (json['page_size'] as num).toInt(),
);

ListingLimitsDto _$ListingLimitsDtoFromJson(Map<String, dynamic> json) => ListingLimitsDto(
  maxPhotos: (json['max_photos'] as num).toInt(),
  titleMin: (json['title_min'] as num).toInt(),
  titleMax: (json['title_max'] as num).toInt(),
  descriptionMax: (json['description_max'] as num).toInt(),
);

SearchDto _$SearchDtoFromJson(Map<String, dynamic> json) => SearchDto(
  distanceOptionsKm: (json['distance_options_km'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
);
