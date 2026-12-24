import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';

/// Finding items: search, map, similar items and saved searches.
abstract interface class DiscoveryRepository {
  Future<Result<CursorPage<ItemCard>>> search(
    SearchFilters filters,
    ItemSort sort, {
    GeoPoint? near,
    String? cursor,
    CancelToken? cancelToken,
  });

  Future<Result<int>> count(SearchFilters filters, {GeoPoint? near, CancelToken? cancelToken});

  /// Markers inside south-west / north-east corners.
  Future<Result<List<MapMarkerItem>>> map(
    SearchFilters filters,
    GeoPoint southWest,
    GeoPoint northEast, {
    CancelToken? cancelToken,
  });

  Future<Result<List<ItemCard>>> similar(String itemId);
  Future<Result<List<SearchSuggestion>>> suggestions(String query, {CancelToken? cancelToken});

  Future<Result<CursorPage<ItemCard>>> favorites(String? cursor, {CancelToken? cancelToken});

  Future<Result<List<SavedSearch>>> savedSearches();
  Future<Result<SavedSearch>> saveSearch(String name, SearchFilters filters);
  Future<Result<SavedSearch>> setAlert(String id, {required bool enabled});
  Future<Result<void>> deleteSavedSearch(String id);
}

/// The member's favourite item ids, shared by every screen so a heart tapped on one card
/// shows everywhere. Optimistic: flips at once and rolls back if the server refuses.
abstract interface class FavoritesRepository {
  Stream<Set<String>> get changes;
  bool isFavorite(String itemId, {bool? serverValue});
  Future<Result<bool>> toggle(String itemId, {required bool currentlyFavorite});

  /// Remembers what the server said for items on screen.
  void remember(Iterable<ItemCard> items);
  void clear();
}

/// Searches typed on this device, newest first.
abstract interface class RecentSearchesStore {
  List<String> load();
  Future<void> add(String query);
  Future<void> remove(String query);
  Future<void> clear();
}
