import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/api_response.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/storage/key_value_store.dart';
import 'package:fit_wear/features/listing/data/services/listing_api_service.dart';
import 'package:fit_wear/features/listing/data/services/listing_mappers.dart';
import 'package:fit_wear/features/listing/domain/models/listing_draft.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:injectable/injectable.dart';

/// Items, their photos and fee previews through the API.
@LazySingleton(as: ListingRepository)
class ListingRepositoryImpl with RepositoryGuard implements ListingRepository {
  ListingRepositoryImpl(this._api, this.errorMapper);

  final ListingApiService _api;

  @override
  final ErrorMapper errorMapper;

  Future<Result<ItemDetails>> _details(Future<Map<String, dynamic>> Function() call) =>
      guard(() async => ListingMappers.details(await call()));

  @override
  Future<Result<ItemDetails>> createDraft(ListingDraft draft, {required String idempotencyKey}) =>
      _details(() => _api.create(draft.toApi(), idempotencyKey));

  @override
  Future<Result<ItemDetails>> save(String id, ListingDraft draft) =>
      _details(() => _api.update(id, draft.toApi()));

  @override
  Future<Result<ItemDetails>> item(String id, {CancelToken? cancelToken}) =>
      _details(() => _api.item(id, cancelToken: cancelToken));

  @override
  Future<Result<ItemDetails>> publish(String id) => _details(() => _api.publish(id));

  @override
  Future<Result<ItemDetails>> setPaused(String id, {required bool paused}) =>
      _details(() => _api.setStatus(id, paused ? 'paused' : 'active'));

  @override
  Future<Result<void>> delete(String id) => guard(() => _api.delete(id));

  @override
  Future<Result<ItemPhoto>> uploadPhoto(
    String id,
    String filePath, {
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  }) => guard(
    () async => ListingMappers.photo(
      await _api.uploadPhoto(id, filePath, onProgress: onProgress, cancelToken: cancelToken),
    ),
  );

  @override
  Future<Result<void>> deletePhoto(String id, int photoId) =>
      guard(() => _api.deletePhoto(id, photoId));

  @override
  Future<Result<List<ItemPhoto>>> reorderPhotos(String id, List<int> photoIds) => guard(
    () async => (await _api.reorderPhotos(id, photoIds)).map(ListingMappers.photo).toList(),
  );

  @override
  Future<Result<CursorPage<ItemCard>>> myItems(
    MyItemsTab tab,
    String? cursor, {
    CancelToken? cancelToken,
  }) => guard(() async => _page(await _api.myItems(tab.name, cursor, cancelToken: cancelToken)));

  @override
  Future<Result<SellerSummary>> seller(String id) =>
      guard(() async => ListingMappers.seller(await _api.user(id)));

  @override
  Future<Result<CursorPage<ItemCard>>> sellerItems(
    String id,
    String? cursor, {
    CancelToken? cancelToken,
  }) => guard(() async => _page(await _api.userItems(id, cursor, cancelToken: cancelToken)));

  @override
  Future<Result<FeePreview>> feePreview(int priceMinor, {CancelToken? cancelToken}) =>
      guard(() async {
        final json = await _api.feePreview(priceMinor, cancelToken: cancelToken);
        return FeePreview(
          priceMinor: (json['price_minor'] as num).toInt(),
          commissionMinor: (json['commission_minor'] as num).toInt(),
          commissionVatMinor: (json['commission_vat_minor'] as num).toInt(),
          sellerReceivesMinor: (json['seller_receives_minor'] as num).toInt(),
          currency: json['currency'] as String,
        );
      });

  static CursorPage<ItemCard> _page(ApiResponse response) => CursorPage(
    items: response.dataAsList.map(ListingMappers.card).toList(),
    nextCursor: response.meta?['next_cursor'] as String?,
  );
}

/// The unfinished new item, kept on the phone.
@LazySingleton(as: ListingDraftStore)
class ListingDraftStoreImpl implements ListingDraftStore {
  ListingDraftStoreImpl(this._store);

  static const _key = 'listing.new_draft';

  final KeyValueStore _store;

  @override
  ListingDraft? load() {
    final raw = _store.getString(_key);
    if (raw == null) return null;
    try {
      return ListingDraft.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> save(ListingDraft draft) => _store.setString(_key, jsonEncode(draft.toJson()));

  @override
  Future<void> clear() => _store.remove(_key);
}
