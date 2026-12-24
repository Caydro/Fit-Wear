import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';

/// Everything the app can do with deals and reviews.
abstract interface class DealsRepository {
  Future<Result<CursorPage<Deal>>> list({
    DealsRoleFilter? role,
    bool? open,
    String? cursor,
    CancelToken? cancelToken,
  });

  Future<Result<Deal>> get(String id, {CancelToken? cancelToken});

  /// Sends a new offer, purchase, exchange or request. [idempotencyKey] makes a retry safe.
  Future<Result<Deal>> open(String itemId, DealTerms terms, {required String idempotencyKey});

  Future<Result<Deal>> counter(String id, DealTerms terms);
  Future<Result<Deal>> accept(String id);
  Future<Result<Deal>> decline(String id);
  Future<Result<Deal>> cancel(String id, {String? reason});
  Future<Result<Deal>> arrange(
    String id, {
    required DeliveryMethod delivery,
    PaymentMethod? payment,
    String? note,
  });
  Future<Result<Deal>> markShipped(String id);
  Future<Result<Deal>> confirmReceived(String id);
  Future<Result<void>> review(String id, {required int rating, String? comment});

  /// Opens the provider's hosted checkout for the member who pays.
  Future<Result<CheckoutLink>> pay(String id);
  Future<Result<Deal>> openDispute(String id, {required DisputeReason reason, String? details});
  Future<Result<Deal>> withdrawDispute(String id);

  Future<Result<CursorPage<Review>>> userReviews(
    String userId,
    String? cursor, {
    CancelToken? cancelToken,
  });
}
