import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/api_response.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/storage/key_value_store.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/discovery/data/services/discovery_api_service.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:fit_wear/features/listing/data/services/listing_mappers.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:injectable/injectable.dart';

/// Search, map and saved searches through the API.
@LazySingleton(as: DiscoveryRepository)
class DiscoveryRepositoryImpl with RepositoryGuard implements DiscoveryRepository {
  DiscoveryRepositoryImpl(this._api, this._favorites, this.errorMapper);

  final DiscoveryApiService _api;
  final FavoritesRepository _favorites;

  @override
  final ErrorMapper errorMapper;

  CursorPage<ItemCard> _page(ApiResponse response) {
    final items = response.dataAsList.map(ListingMappers.card).toList();
    _favorites.remember(items);
    return CursorPage(items: items, nextCursor: response.meta?['next_cursor'] as String?);
  }

  @override
  Future<Result<CursorPage<ItemCard>>> search(
    SearchFilters filters,
    ItemSort sort, {
    GeoPoint? near,
    String? cursor,
    CancelToken? cancelToken,
  }) => guard(
    () async => _page(
      await _api.items({
        ...filters.toQuery(near: near),
        'sort': sortToApi(sort),
        'cursor': ?cursor,
      }, cancelToken: cancelToken),
    ),
  );

  @override
  Future<Result<int>> count(SearchFilters filters, {GeoPoint? near, CancelToken? cancelToken}) =>
      guard(
        () async =>
            ((await _api.count(filters.toQuery(near: near), cancelToken: cancelToken))['count']
                    as num)
                .toInt(),
      );

  @override
  Future<Result<List<MapMarkerItem>>> map(
    SearchFilters filters,
    GeoPoint southWest,
    GeoPoint northEast, {
    CancelToken? cancelToken,
  }) => guard(() async {
    final response = await _api.map({
      ...filters.toQuery(),
      'bbox':
          '${southWest.latitude},${southWest.longitude},${northEast.latitude},${northEast.longitude}',
    }, cancelToken: cancelToken);
    return [
      for (final json in response.dataAsList)
        MapMarkerItem(
          id: json['id'] as String,
          point: GeoPoint(
            (json['latitude'] as num).toDouble(),
            (json['longitude'] as num).toDouble(),
          ),
          title: json['title'] as String?,
          dealType: enumFromApi(DealType.values, json['deal_type']),
          price: ListingMappers.money(json['price']),
          coverUrl: json['cover_url'] as String?,
        ),
    ];
  });

  @override
  Future<Result<List<ItemCard>>> similar(String itemId) => guard(() async {
    final items = (await _api.similar(itemId)).map(ListingMappers.card).toList();
    _favorites.remember(items);
    return items;
  });

  @override
  Future<Result<List<SearchSuggestion>>> suggestions(String query, {CancelToken? cancelToken}) =>
      guard(
        () async => [
          for (final json in await _api.suggestions(query, cancelToken: cancelToken))
            SearchSuggestion(
              type: json['type'] == 'brand' ? SuggestionType.brand : SuggestionType.category,
              id: (json['id'] as num).toInt(),
              label: json['label'] as String,
            ),
        ],
      );

  @override
  Future<Result<CursorPage<ItemCard>>> favorites(String? cursor, {CancelToken? cancelToken}) =>
      guard(() async => _page(await _api.favorites(cursor, cancelToken: cancelToken)));

  @override
  Future<Result<List<SavedSearch>>> savedSearches() =>
      guard(() async => (await _api.savedSearches()).map(_saved).toList());

  @override
  Future<Result<SavedSearch>> saveSearch(String name, SearchFilters filters) =>
      guard(() async => _saved(await _api.createSavedSearch(name, filters.toSavedJson())));

  @override
  Future<Result<SavedSearch>> setAlert(String id, {required bool enabled}) =>
      guard(() async => _saved(await _api.updateSavedSearch(id, alertEnabled: enabled)));

  @override
  Future<Result<void>> deleteSavedSearch(String id) => guard(() => _api.deleteSavedSearch(id));

  static SavedSearch _saved(Map<String, dynamic> json) => SavedSearch(
    id: json['id'] as String,
    name: json['name'] as String,
    filters: SearchFilters.fromSavedJson((json['filters'] as Map).cast<String, dynamic>()),
    alertEnabled: json['alert_enabled'] as bool,
  );
}

/// Saves and removes favourites, and tells every open list about it.
@LazySingleton(as: FavoritesRepository)
class FavoritesRepositoryImpl with RepositoryGuard implements FavoritesRepository {
  FavoritesRepositoryImpl(this._api, this.errorMapper, AuthRepository auth) {
    // A different member (or a guest) must not see the previous member's hearts.
    _authSubscription = auth.userChanges.listen((_) => clear());
  }

  final DiscoveryApiService _api;
  late final StreamSubscription<Object?> _authSubscription;

  @override
  final ErrorMapper errorMapper;

  final Map<String, bool> _known = {};
  final _controller = StreamController<Set<String>>.broadcast();
  final Set<String> _inFlight = {};

  Set<String> get _ids => {
    for (final e in _known.entries)
      if (e.value) e.key,
  };

  @override
  Stream<Set<String>> get changes => _controller.stream;

  @override
  bool isFavorite(String itemId, {bool? serverValue}) => _known[itemId] ?? serverValue ?? false;

  @override
  void remember(Iterable<ItemCard> items) {
    var changed = false;
    for (final item in items) {
      if (item.isFavorite != null &&
          !_inFlight.contains(item.id) &&
          _known[item.id] != item.isFavorite) {
        _known[item.id] = item.isFavorite!;
        changed = true;
      }
    }
    if (changed) _controller.add(_ids);
  }

  @override
  Future<Result<bool>> toggle(String itemId, {required bool currentlyFavorite}) async {
    if (!_inFlight.add(itemId)) return Ok(currentlyFavorite);
    final next = !currentlyFavorite;
    _known[itemId] = next;
    _controller.add(_ids);
    final result = await guard(() => next ? _api.favorite(itemId) : _api.unfavorite(itemId));
    _inFlight.remove(itemId);
    if (result case Err(:final failure)) {
      _known[itemId] = currentlyFavorite;
      _controller.add(_ids);
      return Err(failure);
    }
    return Ok(next);
  }

  @override
  void clear() {
    _known.clear();
    _controller.add(const {});
  }

  /// App-lifetime singleton; kept for tests that build their own instance.
  Future<void> dispose() async {
    await _authSubscription.cancel();
    await _controller.close();
  }
}

/// The last searches, kept only on this phone.
@LazySingleton(as: RecentSearchesStore)
class RecentSearchesStoreImpl implements RecentSearchesStore {
  RecentSearchesStoreImpl(this._store);

  static const _key = 'search.recent';
  static const _max = 10;

  final KeyValueStore _store;

  @override
  List<String> load() {
    final raw = _store.getString(_key);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List).cast<String>();
    } on Object {
      return const [];
    }
  }

  @override
  Future<void> add(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final next = [
      q,
      ...load().where((e) => e.toLowerCase() != q.toLowerCase()),
    ].take(_max).toList();
    await _store.setString(_key, jsonEncode(next));
  }

  @override
  Future<void> remove(String query) =>
      _store.setString(_key, jsonEncode(load().where((e) => e != query).toList()));

  @override
  Future<void> clear() => _store.remove(_key);
}
