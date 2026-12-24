import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/listing/domain/models/listing_draft.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

/// The groups on "My listings".
enum MyItemsTab { active, draft, paused, closed }

/// Everything the app can do with items and member profiles.
abstract interface class ListingRepository {
  Future<Result<ItemDetails>> createDraft(ListingDraft draft, {required String idempotencyKey});
  Future<Result<ItemDetails>> save(String id, ListingDraft draft);
  Future<Result<ItemDetails>> item(String id, {CancelToken? cancelToken});

  /// Field errors come back as ValidationFailure; account blockers as
  /// ForbiddenFailure with code `phone_unverified` / `terms_required`.
  Future<Result<ItemDetails>> publish(String id);
  Future<Result<ItemDetails>> setPaused(String id, {required bool paused});
  Future<Result<void>> delete(String id);

  Future<Result<ItemPhoto>> uploadPhoto(
    String id,
    String filePath, {
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  });
  Future<Result<void>> deletePhoto(String id, int photoId);
  Future<Result<List<ItemPhoto>>> reorderPhotos(String id, List<int> photoIds);

  Future<Result<CursorPage<ItemCard>>> myItems(
    MyItemsTab tab,
    String? cursor, {
    CancelToken? cancelToken,
  });
  Future<Result<SellerSummary>> seller(String id);
  Future<Result<CursorPage<ItemCard>>> sellerItems(
    String id,
    String? cursor, {
    CancelToken? cancelToken,
  });
  Future<Result<FeePreview>> feePreview(int priceMinor, {CancelToken? cancelToken});
}

/// The "new listing" form saved on the device between app sessions.
abstract interface class ListingDraftStore {
  ListingDraft? load();
  Future<void> save(ListingDraft draft);
  Future<void> clear();
}
