import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

/// Any list of live items: a Home tab, search results, a saved search.
/// The member's area is looked up once per refresh so distances stay consistent across pages.
class ItemFeedViewModel extends PagedListViewModel<ItemCard> {
  ItemFeedViewModel(this._discovery, this._area, {SearchFilters? filters, ItemSort? sort})
    : _filters = filters ?? const SearchFilters(),
      _sort = sort ?? ItemSort.newest;

  final DiscoveryRepository _discovery;
  final SearchAreaRepository _area;

  SearchFilters _filters;
  ItemSort _sort;
  SearchArea _currentArea = const SearchArea();

  SearchFilters get filters => _filters;
  ItemSort get sort => _sort;
  SearchArea get area => _currentArea;

  /// New filters or order; reloads from the first page when anything changed.
  Future<void> update({SearchFilters? filters, ItemSort? sort}) async {
    final nextFilters = filters ?? _filters;
    final nextSort = sort ?? _sort;
    if (nextFilters == _filters && nextSort == _sort) return;
    _filters = nextFilters;
    _sort = nextSort;
    await refresh();
  }

  @override
  Future<Result<CursorPage<ItemCard>>> fetchPage(String? cursor, CancelToken cancelToken) async {
    if (cursor == null) _currentArea = await _area.current();
    return await _discovery.search(
      _filters,
      _sort,
      near: _currentArea.point,
      cursor: cursor,
      cancelToken: cancelToken,
    );
  }

  @override
  Object idOf(ItemCard item) => item.id;
}

/// Saved items. An item un-hearted elsewhere disappears from this list at once.
class FavoritesViewModel extends PagedListViewModel<ItemCard> {
  FavoritesViewModel(this._discovery, FavoritesRepository favorites) {
    _subscription = favorites.changes.listen(
      (_) => removeWhere((item) => !favorites.isFavorite(item.id, serverValue: true)),
    );
  }

  final DiscoveryRepository _discovery;
  late final StreamSubscription<Set<String>> _subscription;

  @override
  Future<Result<CursorPage<ItemCard>>> fetchPage(String? cursor, CancelToken cancelToken) =>
      _discovery.favorites(cursor, cancelToken: cancelToken);

  @override
  Object idOf(ItemCard item) => item.id;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
