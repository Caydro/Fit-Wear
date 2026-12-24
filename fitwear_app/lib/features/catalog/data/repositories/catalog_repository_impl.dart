import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/services/current_locale.dart';
import 'package:fit_wear/features/auth/data/models/app_user_dto.dart';
import 'package:fit_wear/features/catalog/data/services/catalog_api_service.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:injectable/injectable.dart';

/// Loads the lists once and keeps them while the app is open; they rarely change.
@LazySingleton(as: CatalogRepository)
class CatalogRepositoryImpl with RepositoryGuard implements CatalogRepository {
  CatalogRepositoryImpl(this._api, this._locale, this.errorMapper);

  final CatalogApiService _api;
  final CurrentLocale _locale;

  @override
  final ErrorMapper errorMapper;

  final Map<String, List<SizeSystem>> _sizes = {};
  final Map<String, List<City>> _cities = {};

  @override
  Future<Result<List<SizeSystem>>> sizeSystems() async {
    final cached = _sizes[_locale.languageCode];
    if (cached != null) return Ok(cached);
    return await guard(() async {
      final systems = [
        for (final json in await _api.sizeSystems())
          SizeSystem(
            id: (json['id'] as num).toInt(),
            code: json['code'] as String,
            name: json['name'] as String,
            values: [
              for (final value in (json['values'] as List).cast<Map<String, dynamic>>())
                SizeValue(
                  id: (value['id'] as num).toInt(),
                  value: value['value'] as String,
                  label: value['label'] as String,
                  conversions: (value['conversions'] as Map?)?.cast<String, num>(),
                ),
            ],
          ),
      ];
      return _sizes[_locale.languageCode] = systems;
    });
  }

  @override
  Future<Result<List<City>>> cities() async {
    final cached = _cities[_locale.languageCode];
    if (cached != null) return Ok(cached);
    return await guard(() async {
      final cities = [for (final json in await _api.cities()) CityDto.fromJson(json).toDomain()];
      return _cities[_locale.languageCode] = cities;
    });
  }

  final Map<String, ListingLookups> _lookups = {};

  @override
  Future<Result<ListingLookups>> listingLookups() async {
    final cached = _lookups[_locale.languageCode];
    if (cached != null) return Ok(cached);
    final sizes = await sizeSystems();
    if (sizes case Err(:final failure)) return Err(failure);
    return await guard(() async {
      final (categories, materials, colors, tags) = await (
        _api.categories(),
        _api.materials(),
        _api.colors(),
        _api.tags(),
      ).wait;
      return _lookups[_locale.languageCode] = ListingLookups(
        categories: categories.map(_category).toList(),
        materials: materials.map(_option).toList(),
        colors: [
          for (final json in colors)
            ColorOption(
              id: (json['id'] as num).toInt(),
              slug: json['slug'] as String,
              name: json['name'] as String,
              hex: json['hex'] as String,
            ),
        ],
        tags: tags.map(_option).toList(),
        sizeSystems: sizes.valueOrNull!,
      );
    });
  }

  @override
  Future<Result<List<BrandOption>>> searchBrands(String query, {CancelToken? cancelToken}) => guard(
    () async => [
      for (final json in await _api.brands(query, cancelToken: cancelToken))
        BrandOption(
          id: (json['id'] as num).toInt(),
          name: json['name'] as String,
          isLocal: json['is_local'] as bool,
        ),
    ],
  );

  static CategoryNode _category(Map<String, dynamic> json) => CategoryNode(
    id: (json['id'] as num).toInt(),
    slug: json['slug'] as String,
    name: json['name'] as String,
    audiences: (json['audiences'] as List).cast<String>(),
    sizeSystems: ((json['size_systems'] as List?) ?? const []).cast<String>(),
    children: ((json['children'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .map(_category)
        .toList(),
  );

  static LookupOption _option(Map<String, dynamic> json) => LookupOption(
    id: (json['id'] as num).toInt(),
    slug: json['slug'] as String,
    name: json['name'] as String,
    group: json['group'] as String?,
  );

  @override
  void clear() {
    _lookups.clear();
    _sizes.clear();
    _cities.clear();
  }
}
