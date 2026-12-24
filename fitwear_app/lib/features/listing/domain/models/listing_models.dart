import 'package:equatable/equatable.dart';

/// How worn an item is, best first.
enum ItemCondition { newWithTags, newWithoutTags, likeNew, good, fair }

/// What the owner wants for an item.
enum DealType { exchange, sell, exchangeOrSell, giveAway }

/// Who pays for shipping.
enum ShippingPayer { seller, buyer }

/// Where an item stands; only active ones are found by others.
enum ItemStatus {
  draft,
  pendingReview,
  active,
  paused,
  reserved,
  sold,
  exchanged,
  givenAway,
  hidden,
}

/// API values are snake_case; Dart enums are camelCase.
String enumToApi(Enum value) =>
    value.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

T? enumFromApi<T extends Enum>(List<T> values, Object? api) {
  if (api is! String) return null;
  for (final value in values) {
    if (enumToApi(value) == api) return value;
  }
  return null;
}

/// What a deal type means for the form and the buttons.
extension DealTypeX on DealType {
  bool get needsPrice => this == DealType.sell || this == DealType.exchangeOrSell;
  bool get acceptsExchange => this == DealType.exchange || this == DealType.exchangeOrSell;
}

/// An amount in the smallest unit (piastres), so nothing is lost to rounding.
class Money extends Equatable {
  const Money(this.amountMinor, this.currency);

  final int amountMinor;
  final String currency;

  @override
  List<Object?> get props => [amountMinor, currency];
}

/// One photo in the three sizes the server makes.
class ItemPhoto extends Equatable {
  const ItemPhoto({
    required this.id,
    required this.thumbUrl,
    required this.mediumUrl,
    required this.largeUrl,
  });

  final int id;
  final String thumbUrl;
  final String mediumUrl;
  final String largeUrl;

  @override
  List<Object?> get props => [id, thumbUrl, mediumUrl, largeUrl];
}

/// What anyone may know about a member. Never phone, email or exact place.
class SellerSummary extends Equatable {
  const SellerSummary({
    required this.id,
    required this.isPhoneVerified,
    required this.isIdVerified,
    required this.ratingAvg,
    required this.ratingCount,
    required this.completedDeals,
    this.name,
    this.avatarUrl,
    this.city,
    this.responseTimeMinutes,
    this.memberSince,
    this.bio,
    this.activeItemsCount,
  });

  final String id;
  final String? name;
  final String? avatarUrl;
  final String? city;
  final bool isPhoneVerified;
  final bool isIdVerified;
  final double ratingAvg;
  final int ratingCount;
  final int completedDeals;
  final int? responseTimeMinutes;
  final DateTime? memberSince;
  final String? bio;
  final int? activeItemsCount;

  @override
  List<Object?> get props => [
    id,
    name,
    avatarUrl,
    city,
    isPhoneVerified,
    isIdVerified,
    ratingAvg,
    ratingCount,
    completedDeals,
    responseTimeMinutes,
    memberSince,
    bio,
    activeItemsCount,
  ];
}

/// An item as shown in lists.
class ItemCard extends Equatable {
  const ItemCard({
    required this.id,
    required this.status,
    this.title,
    this.coverUrl,
    this.dealType,
    this.price,
    this.sizeLabel,
    this.area,
    this.city,
    this.distanceKm,
    this.isFavorite,
  });

  final String id;
  final ItemStatus status;
  final String? title;
  final String? coverUrl;

  /// Rounded, from the fuzzed point; only when a location was sent.
  final double? distanceKm;

  /// Null for guests.
  final bool? isFavorite;
  final DealType? dealType;
  final Money? price;
  final String? sizeLabel;
  final String? area;
  final String? city;

  @override
  List<Object?> get props => [
    id,
    status,
    title,
    coverUrl,
    dealType,
    price,
    sizeLabel,
    area,
    city,
    distanceKm,
    isFavorite,
  ];
}

/// An id with its name, e.g. a material or a style.
class NamedRef extends Equatable {
  const NamedRef(this.id, this.name);

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Everything on an item's page.
class ItemDetails extends Equatable {
  const ItemDetails({
    required this.id,
    required this.status,
    required this.isOwner,
    required this.photos,
    required this.seller,
    required this.negotiable,
    required this.allowCashMeetup,
    required this.deliveryMeetup,
    required this.deliveryShipping,
    this.title,
    this.description,
    this.categoryId,
    this.categoryName,
    this.parentCategoryName,
    this.brandId,
    this.brandName,
    this.brandIsLocal = false,
    this.brandOther,
    this.audience,
    this.condition,
    this.sizeValueId,
    this.sizeLabel,
    this.sizeSystem,
    this.sizeConversions,
    this.materials = const [],
    this.materialOther,
    this.colors = const [],
    this.colorIds = const [],
    this.tags = const [],
    this.measurements = const {},
    this.dealType,
    this.price,
    this.wantedText,
    this.wantedCategories = const [],
    this.wantedSizes = const [],
    this.publicLatitude,
    this.publicLongitude,
    this.exactLatitude,
    this.exactLongitude,
    this.area,
    this.city,
    this.shippingPaidBy,
    this.viewsCount = 0,
    this.favoritesCount = 0,
    this.publishedAt,
    this.missingFields = const {},
    this.isFavorite = false,
    this.moderationNote,
  });

  final String id;
  final ItemStatus status;
  final bool isOwner;
  final String? title;
  final String? description;
  final int? categoryId;
  final String? categoryName;
  final String? parentCategoryName;
  final int? brandId;
  final String? brandName;
  final bool brandIsLocal;
  final String? brandOther;
  final String? audience;
  final ItemCondition? condition;
  final int? sizeValueId;
  final String? sizeLabel;
  final String? sizeSystem;
  final Map<String, num>? sizeConversions;
  final List<NamedRef> materials;
  final String? materialOther;
  final List<String> colors;
  final List<int> colorIds;
  final List<NamedRef> tags;
  final Map<String, int> measurements;
  final DealType? dealType;
  final Money? price;
  final bool negotiable;
  final bool allowCashMeetup;
  final String? wantedText;
  final List<NamedRef> wantedCategories;
  final List<NamedRef> wantedSizes;
  final double? publicLatitude;
  final double? publicLongitude;
  final double? exactLatitude;
  final double? exactLongitude;
  final String? area;
  final String? city;
  final bool deliveryMeetup;
  final bool deliveryShipping;
  final ShippingPayer? shippingPaidBy;
  final List<ItemPhoto> photos;
  final SellerSummary seller;
  final int viewsCount;
  final int favoritesCount;
  final DateTime? publishedAt;

  /// Owner only: field -> what is still missing before publishing.
  final Map<String, String> missingFields;
  final bool isFavorite;

  /// Owner only: why the item waits for review or was hidden.
  final String? moderationNote;

  String? get displayBrand => brandName ?? brandOther;

  @override
  List<Object?> get props => [
    id,
    status,
    isOwner,
    title,
    description,
    categoryId,
    brandId,
    brandOther,
    audience,
    condition,
    sizeValueId,
    materials,
    materialOther,
    colorIds,
    tags,
    measurements,
    dealType,
    price,
    negotiable,
    allowCashMeetup,
    wantedText,
    wantedCategories,
    wantedSizes,
    publicLatitude,
    publicLongitude,
    exactLatitude,
    exactLongitude,
    area,
    city,
    deliveryMeetup,
    deliveryShipping,
    shippingPaidBy,
    photos,
    seller,
    viewsCount,
    favoritesCount,
    publishedAt,
    missingFields,
    isFavorite,
    moderationNote,
  ];
}

/// What the seller would get after our fee and VAT, worked out by the server.
class FeePreview extends Equatable {
  const FeePreview({
    required this.priceMinor,
    required this.commissionMinor,
    required this.commissionVatMinor,
    required this.sellerReceivesMinor,
    required this.currency,
  });

  final int priceMinor;
  final int commissionMinor;
  final int commissionVatMinor;
  final int sellerReceivesMinor;
  final String currency;

  @override
  List<Object?> get props => [
    priceMinor,
    commissionMinor,
    commissionVatMinor,
    sellerReceivesMinor,
    currency,
  ];
}

/// Why publishing was refused, when it isn't a field problem.
enum PublishBlocker { phoneUnverified, termsRequired }
