import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';

/// Lookup lists from the API, cached in memory per app language.
abstract interface class CatalogRepository {
  Future<Result<List<SizeSystem>>> sizeSystems();
  Future<Result<List<City>>> cities();

  /// Categories, materials, colours, tags and sizes for the listing form.
  Future<Result<ListingLookups>> listingLookups();

  Future<Result<List<BrandOption>>> searchBrands(String query, {CancelToken? cancelToken});

  /// Drops cached lists (after a language change).
  void clear();
}
