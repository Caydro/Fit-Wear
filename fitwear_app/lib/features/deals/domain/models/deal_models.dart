import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

/// How a deal started: buying at the price, an offer, an exchange, or asking for a free item.
enum DealKind { purchase, offer, exchange, request }

/// Where a deal stands. Only the server moves it; the app asks.
enum DealStatus {
  pending,
  countered,
  accepted,
  awaitingPayment,
  scheduled,
  shipped,
  disputed,
  completed,
  declined,
  expired,
  cancelled,
}

/// What this member may do now. The server decides and sends the list.
enum DealAction {
  accept,
  decline,
  counter,
  cancel,
  arrange,
  pay,
  markShipped,
  confirmReceived,
  dispute,
  withdrawDispute,
  review,
}

/// Why a buyer reports a problem.
enum DisputeReason { notReceived, notAsDescribed, wrongSize, counterfeit, other }

/// Where the money of a deal is.
enum PaymentStatus { pending, paid, failed, released, refunded, partiallyRefunded }

/// Which side of a deal this member is on.
enum DealRole { buyer, seller }

/// One of the two sides, e.g. who adds money to an exchange.
enum DealParty { buyer, seller }

/// Meeting in person or shipping.
enum DeliveryMethod { meetup, shipping }

/// Paying in the app (held until the item arrives) or cash.
enum PaymentMethod { inApp, cash }

/// Deals where the member sells, or where they buy.
enum DealsRoleFilter { buying, selling }

/// Groups of deal states the pages ask about.
extension DealStatusX on DealStatus {
  bool get isNegotiating => this == DealStatus.pending || this == DealStatus.countered;

  bool get isInProgress =>
      this == DealStatus.accepted ||
      this == DealStatus.awaitingPayment ||
      this == DealStatus.scheduled ||
      this == DealStatus.shipped ||
      this == DealStatus.disputed;

  bool get isOpen => isNegotiating || isInProgress;
}

/// One line of a deal's history.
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

/// The in-app payment of a deal, as the API shows it.
class DealPayment extends Equatable {
  const DealPayment({
    required this.status,
    required this.payerIsMe,
    required this.total,
    this.item,
    this.topUp,
    this.protectionFee,
    this.refunded,
  });

  final PaymentStatus status;
  final bool payerIsMe;
  final Money total;
  final Money? item;
  final Money? topUp;
  final Money? protectionFee;
  final Money? refunded;

  @override
  List<Object?> get props => [status, payerIsMe, total, item, topUp, protectionFee, refunded];
}

/// A reported problem and what came of it.
class DealDispute extends Equatable {
  const DealDispute({
    required this.status,
    required this.reason,
    required this.openedByMe,
    this.resolutionNote,
  });

  final String status;
  final DisputeReason reason;
  final bool openedByMe;
  final String? resolutionNote;

  @override
  List<Object?> get props => [status, reason, openedByMe, resolutionNote];
}

/// Where to send the payer to pay, and the page that means "done".
class CheckoutLink extends Equatable {
  const CheckoutLink({required this.url, required this.returnUrl, required this.total});

  final Uri url;
  final Uri returnUrl;
  final Money total;

  @override
  List<Object?> get props => [url, returnUrl, total];
}

/// One deal between two members, seen from this member's side.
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
    this.payment,
    this.dispute,
  });

  final DealPayment? payment;
  final DealDispute? dispute;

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
    payment,
    dispute,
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

/// What one member wrote about another after a deal.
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
