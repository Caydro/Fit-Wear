import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

enum DealKind { purchase, offer, exchange, request }

enum DealStatus {
  pending,
  countered,
  accepted,
  scheduled,
  shipped,
  completed,
  declined,
  expired,
  cancelled,
}

enum DealAction { accept, decline, counter, cancel, arrange, markShipped, confirmReceived, review }

enum DealRole { buyer, seller }

enum DealParty { buyer, seller }

enum DeliveryMethod { meetup, shipping }

enum PaymentMethod { inApp, cash }

enum DealsRoleFilter { buying, selling }

extension DealStatusX on DealStatus {
  bool get isNegotiating => this == DealStatus.pending || this == DealStatus.countered;

  bool get isInProgress =>
      this == DealStatus.accepted || this == DealStatus.scheduled || this == DealStatus.shipped;

  bool get isOpen => isNegotiating || isInProgress;
}

class DealEvent extends Equatable {
  const DealEvent({required this.type, required this.byMe, required this.at, this.data = const {}});

  final String type;
  final bool byMe;
  final DateTime? at;
  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [type, byMe, at, data];
}

/// Delivery choices the seller allowed on the item.
class ItemDelivery extends Equatable {
  const ItemDelivery({
    required this.meetup,
    required this.shipping,
    required this.allowCashMeetup,
    this.shippingPaidBy,
  });

  final bool meetup;
  final bool shipping;
  final bool allowCashMeetup;
  final ShippingPayer? shippingPaidBy;

  @override
  List<Object?> get props => [meetup, shipping, allowCashMeetup, shippingPaidBy];
}

class Deal extends Equatable {
  const Deal({
    required this.id,
    required this.conversationId,
    required this.kind,
    required this.status,
    required this.myRole,
    required this.isMyTurn,
    required this.actions,
    required this.item,
    required this.otherParty,
    required this.delivery,
    this.offeredItems = const [],
    this.amount,
    this.topUp,
    this.topUpPayer,
    this.message,
    this.deliveryMethod,
    this.paymentMethod,
    this.arrangementNote,
    this.expiresAt,
    this.buyerReceivedAt,
    this.sellerReceivedAt,
    this.completedAt,
    this.cancelReason,
    this.events = const [],
    this.updatedAt,
  });

  final String id;
  final String conversationId;
  final DealKind kind;
  final DealStatus status;
  final DealRole myRole;
  final bool isMyTurn;
  final Set<DealAction> actions;
  final ItemCard item;
  final List<ItemCard> offeredItems;
  final Money? amount;
  final Money? topUp;
  final DealParty? topUpPayer;
  final String? message;
  final SellerSummary otherParty;
  final ItemDelivery delivery;
  final DeliveryMethod? deliveryMethod;
  final PaymentMethod? paymentMethod;
  final String? arrangementNote;
  final DateTime? expiresAt;
  final DateTime? buyerReceivedAt;
  final DateTime? sellerReceivedAt;
  final DateTime? completedAt;
  final String? cancelReason;
  final List<DealEvent> events;
  final DateTime? updatedAt;

  bool can(DealAction action) => actions.contains(action);

  /// Money changes hands, so a payment method is needed when arranging.
  bool get needsPayment => (amount?.amountMinor ?? 0) > 0 || (topUp?.amountMinor ?? 0) > 0;

  @override
  List<Object?> get props => [
    id,
    conversationId,
    kind,
    status,
    myRole,
    isMyTurn,
    actions,
    item,
    offeredItems,
    amount,
    topUp,
    topUpPayer,
    message,
    otherParty,
    delivery,
    deliveryMethod,
    paymentMethod,
    arrangementNote,
    expiresAt,
    buyerReceivedAt,
    sellerReceivedAt,
    completedAt,
    cancelReason,
    events,
    updatedAt,
  ];
}

/// What a member proposes when opening or countering a deal.
class DealTerms extends Equatable {
  const DealTerms({
    required this.kind,
    this.amountMinor,
    this.offeredItemIds = const [],
    this.topUpMinor,
    this.topUpPayer,
    this.message,
  });

  final DealKind kind;
  final int? amountMinor;
  final List<String> offeredItemIds;
  final int? topUpMinor;
  final DealParty? topUpPayer;
  final String? message;

  Map<String, dynamic> toApi() => {
    'kind': enumToApi(kind),
    'amount_minor': ?amountMinor,
    if (offeredItemIds.isNotEmpty) 'offered_item_ids': offeredItemIds,
    'top_up_minor': ?topUpMinor,
    if (topUpPayer != null) 'top_up_payer': topUpPayer!.name,
    if (message != null && message!.trim().isNotEmpty) 'message': message!.trim(),
  };

  @override
  List<Object?> get props => [kind, amountMinor, offeredItemIds, topUpMinor, topUpPayer, message];
}

class Review extends Equatable {
  const Review({
    required this.id,
    required this.rating,
    required this.reviewerName,
    this.comment,
    this.reviewerAvatarUrl,
    this.createdAt,
  });

  final int id;
  final int rating;
  final String? comment;
  final String? reviewerName;
  final String? reviewerAvatarUrl;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, rating, comment, reviewerName, reviewerAvatarUrl, createdAt];
}
