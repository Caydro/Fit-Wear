import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/api_client.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/listing/data/services/listing_mappers.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/wallet/domain/wallet_models.dart';
import 'package:injectable/injectable.dart';

/// The member's money: balance, history, withdrawals and invoices.
abstract interface class WalletRepository {
  Future<Result<WalletSummary>> summary();
  Future<Result<CursorPage<WalletEntry>>> entries(String? cursor, {CancelToken? cancelToken});
  Future<Result<List<Payout>>> payouts();

  /// [idempotencyKey] makes a retried request safe: one payout, never two.
  Future<Result<Payout>> requestPayout(PayoutRequest request, {required String idempotencyKey});
  Future<Result<CursorPage<InvoiceSummary>>> invoices(String? cursor, {CancelToken? cancelToken});

  /// A short-lived link to the invoice PDF.
  Future<Result<Uri>> invoiceLink(String number);
}

/// The wallet through the API. The app never works out money itself.
@LazySingleton(as: WalletRepository)
class WalletRepositoryImpl with RepositoryGuard implements WalletRepository {
  WalletRepositoryImpl(this._api, this.errorMapper);

  final ApiClient _api;

  @override
  final ErrorMapper errorMapper;

  static DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value) : null;

  @override
  Future<Result<WalletSummary>> summary() => guard(() async {
    final json = (await _api.get('/me/wallet')).dataAsMap;
    final currency = json['currency'] as String;
    Money money(String key) => Money((json[key] as num).toInt(), currency);
    return WalletSummary(
      available: money('available_minor'),
      pending: money('pending_minor'),
      payoutMinimum: money('payout_minimum_minor'),
      payoutFee: money('payout_fee_minor'),
    );
  });

  @override
  Future<Result<CursorPage<WalletEntry>>> entries(String? cursor, {CancelToken? cancelToken}) =>
      guard(() async {
        final response = await _api.get(
          '/me/wallet/transactions',
          query: {'cursor': ?cursor},
          cancelToken: cancelToken,
        );
        return CursorPage(
          items: [
            for (final json in response.dataAsList)
              WalletEntry(
                id: (json['id'] as num).toInt(),
                type: json['type'] as String,
                amount: Money((json['amount_minor'] as num).toInt(), json['currency'] as String),
                at: _date(json['at']),
              ),
          ],
          nextCursor: response.meta?['next_cursor'] as String?,
        );
      });

  @override
  Future<Result<List<Payout>>> payouts() =>
      guard(() async => (await _api.get('/me/payouts')).dataAsList.map(_payout).toList());

  @override
  Future<Result<Payout>> requestPayout(PayoutRequest request, {required String idempotencyKey}) =>
      guard(
        () async => _payout(
          (await _api.post(
            '/me/payouts',
            data: request.toApi(),
            idempotencyKey: idempotencyKey,
          )).dataAsMap,
        ),
      );

  @override
  Future<Result<CursorPage<InvoiceSummary>>> invoices(String? cursor, {CancelToken? cancelToken}) =>
      guard(() async {
        final response = await _api.get(
          '/me/invoices',
          query: {'cursor': ?cursor},
          cancelToken: cancelToken,
        );
        return CursorPage(
          items: [
            for (final json in response.dataAsList)
              InvoiceSummary(
                number: json['number'] as String,
                type: json['type'] as String,
                total: ListingMappers.money(json['total'])!,
                issuedAt: _date(json['issued_at']) ?? DateTime.now(),
              ),
          ],
          nextCursor: response.meta?['next_cursor'] as String?,
        );
      });

  @override
  Future<Result<Uri>> invoiceLink(String number) => guard(
    () async => Uri.parse((await _api.get('/me/invoices/$number/link')).dataAsMap['url'] as String),
  );

  static Payout _payout(Map<String, dynamic> json) => Payout(
    id: json['id'] as String,
    status: enumFromApi(PayoutStatus.values, json['status']) ?? PayoutStatus.requested,
    method: enumFromApi(PayoutMethod.values, json['method']) ?? PayoutMethod.bankAccount,
    amount: ListingMappers.money(json['amount'])!,
    fee: ListingMappers.money(json['fee'])!,
    net: ListingMappers.money(json['net'])!,
    destinationHint: json['destination_hint'] as String?,
    createdAt: _date(json['created_at']),
  );
}
