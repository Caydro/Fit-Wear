import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/deals/data/services/deal_mappers.dart';
import 'package:fit_wear/features/deals/data/services/deals_api_service.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:injectable/injectable.dart';

/// Deals and reviews through the API.
@LazySingleton(as: DealsRepository)
class DealsRepositoryImpl with RepositoryGuard implements DealsRepository {
  DealsRepositoryImpl(this._api, this.errorMapper);

  final DealsApiService _api;

  @override
  final ErrorMapper errorMapper;

  @override
  Future<Result<CursorPage<Deal>>> list({
    DealsRoleFilter? role,
    bool? open,
    String? cursor,
    CancelToken? cancelToken,
  }) => guard(() async {
    final response = await _api.list(
      role: role?.name,
      state: open == null ? null : (open ? 'open' : 'closed'),
      cursor: cursor,
      cancelToken: cancelToken,
    );
    return CursorPage(
      items: response.dataAsList.map(DealMappers.deal).toList(),
      nextCursor: response.meta?['next_cursor'] as String?,
    );
  });

  @override
  Future<Result<Deal>> get(String id, {CancelToken? cancelToken}) =>
      guard(() async => DealMappers.deal(await _api.show(id, cancelToken: cancelToken)));

  @override
  Future<Result<Deal>> open(String itemId, DealTerms terms, {required String idempotencyKey}) =>
      guard(
        () async => DealMappers.deal(
          await _api.open(itemId, terms.toApi(), idempotencyKey: idempotencyKey),
        ),
      );

  @override
  Future<Result<Deal>> counter(String id, DealTerms terms) {
    final body = terms.toApi()
      ..remove('kind')
      ..remove('message');
    return _act(id, 'counter', body);
  }

  @override
  Future<Result<Deal>> accept(String id) => _act(id, 'accept');

  @override
  Future<Result<Deal>> decline(String id) => _act(id, 'decline');

  @override
  Future<Result<Deal>> cancel(String id, {String? reason}) =>
      _act(id, 'cancel', {if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim()});

  @override
  Future<Result<Deal>> arrange(
    String id, {
    required DeliveryMethod delivery,
    PaymentMethod? payment,
    String? note,
  }) => _act(id, 'arrange', {
    'delivery_method': delivery.name,
    if (payment != null) 'payment_method': enumToApi(payment),
    if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
  });

  @override
  Future<Result<Deal>> markShipped(String id) => _act(id, 'ship');

  @override
  Future<Result<Deal>> confirmReceived(String id) => _act(id, 'received');

  @override
  Future<Result<void>> review(String id, {required int rating, String? comment}) =>
      guard(() => _api.review(id, rating, comment));

  @override
  Future<Result<CursorPage<Review>>> userReviews(
    String userId,
    String? cursor, {
    CancelToken? cancelToken,
  }) => guard(() async {
    final response = await _api.userReviews(userId, cursor, cancelToken: cancelToken);
    return CursorPage(
      items: response.dataAsList.map(DealMappers.review).toList(),
      nextCursor: response.meta?['next_cursor'] as String?,
    );
  });

  @override
  Future<Result<CheckoutLink>> pay(String id) =>
      guard(() async => DealMappers.checkout(await _api.action(id, 'pay')));

  @override
  Future<Result<Deal>> openDispute(String id, {required DisputeReason reason, String? details}) =>
      _act(id, 'dispute', {
        'reason': enumToApi(reason),
        if (details != null && details.trim().isNotEmpty) 'details': details.trim(),
      });

  @override
  Future<Result<Deal>> withdrawDispute(String id) => _act(id, 'dispute/withdraw');

  Future<Result<Deal>> _act(String id, String action, [Map<String, dynamic>? body]) =>
      guard(() async => DealMappers.deal(await _api.action(id, action, body)));
}
