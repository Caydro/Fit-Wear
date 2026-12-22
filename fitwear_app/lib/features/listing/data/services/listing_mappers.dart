import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

/// JSON -> domain for listing responses (shapes from the API's ItemResource family).
abstract final class ListingMappers {
  static Money? money(Object? json) {
    if (json is! Map) return null;
    return Money((json['amount_minor'] as num).toInt(), json['currency'] as String);
  }

  static ItemPhoto photo(Map<String, dynamic> json) => ItemPhoto(
    id: (json['id'] as num).toInt(),
    thumbUrl: json['thumb_url'] as String,
    mediumUrl: json['medium_url'] as String,
    largeUrl: json['large_url'] as String,
  );

  static SellerSummary seller(Map<String, dynamic> json) => SellerSummary(
    id: json['id'] as String,
    name: json['name'] as String?,
    avatarUrl: json['avatar_url'] as String?,
    city: json['city'] as String?,
    isPhoneVerified: json['is_phone_verified'] as bool? ?? false,
    isIdVerified: json['is_id_verified'] as bool? ?? false,
    ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0,
    ratingCount: (json['rating_count'] as num?)?.toInt() ?? 0,
    completedDeals: (json['completed_deals_count'] as num?)?.toInt() ?? 0,
    responseTimeMinutes: (json['response_time_minutes'] as num?)?.toInt(),
    memberSince: json['member_since'] == null
        ? null
        : DateTime.parse(json['member_since'] as String),
    bio: json['bio'] as String?,
    activeItemsCount: (json['active_items_count'] as num?)?.toInt(),
  );

  static ItemCard card(Map<String, dynamic> json) => ItemCard(
    id: json['id'] as String,
    status: enumFromApi(ItemStatus.values, json['status']) ?? ItemStatus.draft,
    title: json['title'] as String?,
    coverUrl: json['cover_url'] as String?,
    dealType: enumFromApi(DealType.values, json['deal_type']),
    price: money(json['price']),
    sizeLabel: json['size_label'] as String?,
    area: json['area'] as String?,
    city: json['city'] as String?,
    distanceKm: (json['distance_km'] as num?)?.toDouble(),
    isFavorite: json['is_favorite'] as bool?,
  );

  static List<NamedRef> refs(Object? json, {String nameKey = 'name'}) => [
    for (final entry in (json as List?) ?? const [])
      NamedRef(((entry as Map)['id'] as num).toInt(), entry[nameKey] as String),
  ];

  static ItemDetails details(Map<String, dynamic> json) {
    final category = json['category'] as Map<String, dynamic>?;
    final brand = json['brand'] as Map<String, dynamic>?;
    final size = json['size'] as Map<String, dynamic>?;
    final wanted = (json['wanted'] as Map<String, dynamic>?) ?? const {};
    final location = (json['location'] as Map<String, dynamic>?) ?? const {};
    final delivery = (json['delivery'] as Map<String, dynamic>?) ?? const {};
    final measurements = json['measurements'];
    final missing = json['missing_fields'];
    final colors = ((json['colors'] as List?) ?? const []).cast<Map<String, dynamic>>();
    return ItemDetails(
      id: json['id'] as String,
      status: enumFromApi(ItemStatus.values, json['status']) ?? ItemStatus.draft,
      isOwner: json['is_owner'] as bool? ?? false,
      title: json['title'] as String?,
      description: json['description'] as String?,
      categoryId: (category?['id'] as num?)?.toInt(),
      categoryName: category?['name'] as String?,
      parentCategoryName: (category?['parent'] as Map?)?['name'] as String?,
      brandId: (brand?['id'] as num?)?.toInt(),
      brandName: brand?['name'] as String?,
      brandIsLocal: brand?['is_local'] as bool? ?? false,
      brandOther: json['brand_other'] as String?,
      audience: json['audience'] as String?,
      condition: enumFromApi(ItemCondition.values, json['condition']),
      sizeValueId: (size?['id'] as num?)?.toInt(),
      sizeLabel: size?['label'] as String?,
      sizeSystem: size?['system'] as String?,
      sizeConversions: (size?['conversions'] as Map?)?.cast<String, num>(),
      materials: refs(json['materials']),
      materialOther: json['material_other'] as String?,
      colors: [for (final c in colors) c['name'] as String],
      colorIds: [for (final c in colors) (c['id'] as num).toInt()],
      tags: refs(json['tags']),
      measurements: measurements is Map
          ? {for (final e in measurements.entries) '${e.key}': (e.value as num).toInt()}
          : const {},
      dealType: enumFromApi(DealType.values, json['deal_type']),
      price: money(json['price']),
      negotiable: json['negotiable'] as bool? ?? false,
      allowCashMeetup: json['allow_cash_meetup'] as bool? ?? true,
      wantedText: wanted['text'] as String?,
      wantedCategories: refs(wanted['categories']),
      wantedSizes: refs(wanted['sizes'], nameKey: 'label'),
      publicLatitude: (location['latitude'] as num?)?.toDouble(),
      publicLongitude: (location['longitude'] as num?)?.toDouble(),
      exactLatitude: (location['exact_latitude'] as num?)?.toDouble(),
      exactLongitude: (location['exact_longitude'] as num?)?.toDouble(),
      area: location['area'] as String?,
      city: location['city'] as String?,
      deliveryMeetup: delivery['meetup'] as bool? ?? true,
      deliveryShipping: delivery['shipping'] as bool? ?? false,
      shippingPaidBy: enumFromApi(ShippingPayer.values, delivery['shipping_paid_by']),
      photos: [
        for (final p in ((json['photos'] as List?) ?? const []).cast<Map<String, dynamic>>())
          photo(p),
      ],
      seller: seller(json['seller'] as Map<String, dynamic>),
      viewsCount: (json['views_count'] as num?)?.toInt() ?? 0,
      favoritesCount: (json['favorites_count'] as num?)?.toInt() ?? 0,
      publishedAt: json['published_at'] == null
          ? null
          : DateTime.parse(json['published_at'] as String),
      isFavorite: json['is_favorite'] as bool? ?? false,
      moderationNote: json['moderation_note'] as String?,
      missingFields: missing is Map
          ? {for (final e in missing.entries) '${e.key}': '${e.value}'}
          : const {},
    );
  }
}
