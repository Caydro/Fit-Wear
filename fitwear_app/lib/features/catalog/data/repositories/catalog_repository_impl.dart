import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/services/current_locale.dart';
import 'package:fit_wear/features/auth/data/models/app_user_dto.dart';
import 'package:fit_wear/features/catalog/data/services/catalog_api_service.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:injectable/injectable.dart';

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

  @override
  void clear() {
    _sizes.clear();
    _cities.clear();
  }
}
