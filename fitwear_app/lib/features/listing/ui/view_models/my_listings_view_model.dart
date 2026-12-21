import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';

/// S25: one tab of "My listings" (live, drafts, paused, closed).
class MyListingsViewModel extends PagedListViewModel<ItemCard> {
  MyListingsViewModel(this._listings, this.tab);

  final ListingRepository _listings;
  final MyItemsTab tab;

  @override
  Future<Result<CursorPage<ItemCard>>> fetchPage(String? cursor, CancelToken cancelToken) =>
      _listings.myItems(tab, cursor, cancelToken: cancelToken);

  @override
  Object idOf(ItemCard item) => item.id;
}

/// S24: a seller's live listings.
class SellerItemsViewModel extends PagedListViewModel<ItemCard> {
  SellerItemsViewModel(this._listings, this.sellerId);

  final ListingRepository _listings;
  final String sellerId;

  @override
  Future<Result<CursorPage<ItemCard>>> fetchPage(String? cursor, CancelToken cancelToken) =>
      _listings.sellerItems(sellerId, cursor, cancelToken: cancelToken);

  @override
  Object idOf(ItemCard item) => item.id;
}
