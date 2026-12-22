import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/listing/data/services/listing_mappers.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

/// JSON -> domain for the API's DealResource and ReviewResource.
abstract final class DealMappers {
  static DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value) : null;

  static DealAction? action(Object? value) => switch (value) {
    'accept' => DealAction.accept,
    'decline' => DealAction.decline,
    'counter' => DealAction.counter,
    'cancel' => DealAction.cancel,
    'arrange' => DealAction.arrange,
    'pay' => DealAction.pay,
    'dispute' => DealAction.dispute,
    'withdraw_dispute' => DealAction.withdrawDispute,
    'mark_shipped' => DealAction.markShipped,
    'confirm_received' => DealAction.confirmReceived,
    'review' => DealAction.review,
    _ => null,
  };

  static Deal deal(Map<String, dynamic> json) {
    final delivery = (json['item_delivery'] as Map?)?.cast<String, dynamic>() ?? const {};
    final topUp = json['top_up'] as Map?;
    return Deal(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      kind: enumFromApi(DealKind.values, json['kind']) ?? DealKind.purchase,
      status: enumFromApi(DealStatus.values, json['status']) ?? DealStatus.pending,
      myRole: json['my_role'] == 'seller' ? DealRole.seller : DealRole.buyer,
      isMyTurn: json['is_my_turn'] as bool? ?? false,
      actions: {for (final a in (json['actions'] as List?) ?? const []) ?action(a)},
      item: ListingMappers.card((json['item'] as Map).cast<String, dynamic>()),
      offeredItems: [
        for (final item in (json['offered_items'] as List?) ?? const [])
          ListingMappers.card((item as Map).cast<String, dynamic>()),
      ],
      amount: ListingMappers.money(json['amount']),
      topUp: ListingMappers.money(topUp),
      topUpPayer: switch (topUp?['payer']) {
        'buyer' => DealParty.buyer,
        'seller' => DealParty.seller,
        _ => null,
      },
      message: json['message'] as String?,
      otherParty: ListingMappers.seller((json['other_party'] as Map).cast<String, dynamic>()),
      delivery: ItemDelivery(
        meetup: delivery['meetup'] as bool? ?? true,
        shipping: delivery['shipping'] as bool? ?? false,
        allowCashMeetup: delivery['allow_cash_meetup'] as bool? ?? false,
        shippingPaidBy: enumFromApi(ShippingPayer.values, delivery['shipping_paid_by']),
      ),
      deliveryMethod: enumFromApi(DeliveryMethod.values, json['delivery_method']),
      paymentMethod: enumFromApi(PaymentMethod.values, json['payment_method']),
      arrangementNote: json['arrangement_note'] as String?,
      expiresAt: _date(json['expires_at']),
      buyerReceivedAt: _date(json['buyer_received_at']),
      sellerReceivedAt: _date(json['seller_received_at']),
      completedAt: _date(json['completed_at']),
      cancelReason: json['cancel_reason'] as String?,
      events: [
        for (final e in (json['events'] as List?) ?? const [])
          DealEvent(
            type: (e as Map)['type'] as String,
            byMe: e['by_me'] as bool? ?? false,
            at: _date(e['at']),
            data: (e['data'] as Map?)?.cast<String, dynamic>() ?? const {},
          ),
      ],
      updatedAt: _date(json['updated_at']),
      payment: _payment(json['payment']),
      dispute: _dispute(json['dispute']),
    );
  }

  static DealPayment? _payment(Object? json) {
    if (json is! Map) return null;
    final total = ListingMappers.money(json['total']);
    if (total == null) return null;
    Money? nonZero(Object? value) {
      final money = ListingMappers.money(value);
      return money == null || money.amountMinor == 0 ? null : money;
    }

    return DealPayment(
      status: enumFromApi(PaymentStatus.values, json['status']) ?? PaymentStatus.pending,
      payerIsMe: json['payer_is_me'] as bool? ?? false,
      total: total,
      item: nonZero(json['item']),
      topUp: nonZero(json['top_up']),
      protectionFee: nonZero(json['protection_fee']),
      refunded: nonZero(json['refunded']),
    );
  }

  static DealDispute? _dispute(Object? json) {
    if (json is! Map) return null;
    return DealDispute(
      status: json['status'] as String? ?? 'open',
      reason: enumFromApi(DisputeReason.values, json['reason']) ?? DisputeReason.other,
      openedByMe: json['opened_by_me'] as bool? ?? false,
      resolutionNote: json['resolution_note'] as String?,
    );
  }

  static CheckoutLink checkout(Map<String, dynamic> json) => CheckoutLink(
    url: Uri.parse(json['checkout_url'] as String),
    returnUrl: Uri.parse(json['return_url'] as String),
    total: ListingMappers.money(json['total'])!,
  );

  static Review review(Map<String, dynamic> json) {
    final reviewer = (json['reviewer'] as Map?)?.cast<String, dynamic>() ?? const {};
    return Review(
      id: (json['id'] as num).toInt(),
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      reviewerName: reviewer['name'] as String?,
      reviewerAvatarUrl: reviewer['avatar_url'] as String?,
      createdAt: _date(json['created_at']),
    );
  }
}
