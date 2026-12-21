import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';

/// Lookup lists from the API, cached in memory per app language.
abstract interface class CatalogRepository {
  Future<Result<List<SizeSystem>>> sizeSystems();
  Future<Result<List<City>>> cities();

  /// Drops cached lists (after a language change).
  void clear();
}
