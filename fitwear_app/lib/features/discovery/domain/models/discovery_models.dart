import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';

/// The order of search results.
enum ItemSort { nearest, newest, priceAsc, priceDesc, popular }

/// Only items that can be handed over in this way.
enum DeliveryFilter { meetup, shipping }

/// Every search filter. Sent as query parameters; saved searches store the same keys.
class SearchFilters extends Equatable {
  const SearchFilters({
    this.query = '',
    this.categoryId,
    this.categoryName,
    this.audiences = const {},
    this.sizeValueIds = const {},
    this.mySizes = false,
    this.materialIds = const {},
    this.brandIds = const {},
    this.localBrandsOnly = false,
    this.conditions = const {},
    this.colorIds = const {},
    this.dealTypes = const {},
    this.priceMinMinor,
    this.priceMaxMinor,
    this.radiusKm,
    this.cityId,
    this.delivery,
  });

  factory SearchFilters.fromSavedJson(Map<String, dynamic> json) {
    Set<int> ints(Object? v) => {for (final e in (v as List?) ?? const []) (e as num).toInt()};
    return SearchFilters(
      query: json['q'] as String? ?? '',
      categoryId: (json['category_id'] as num?)?.toInt(),
      audiences: {for (final a in (json['audience'] as List?) ?? const []) '$a'},
      sizeValueIds: ints(json['size_value_ids']),
      mySizes: json['my_sizes'] == 1 || json['my_sizes'] == true,
      materialIds: ints(json['material_ids']),
      brandIds: ints(json['brand_ids']),
      localBrandsOnly: json['local_brands_only'] == 1 || json['local_brands_only'] == true,
      conditions: {
        for (final c in (json['condition'] as List?) ?? const [])
          ?enumFromApi(ItemCondition.values, c),
      },
      colorIds: ints(json['color_ids']),
      dealTypes: {
        for (final d in (json['deal_type'] as List?) ?? const []) ?enumFromApi(DealType.values, d),
      },
      priceMinMinor: (json['price_min'] as num?)?.toInt(),
      priceMaxMinor: (json['price_max'] as num?)?.toInt(),
      radiusKm: (json['radius_km'] as num?)?.toDouble(),
      cityId: (json['city_id'] as num?)?.toInt(),
      delivery: json['delivery'] == null
          ? null
          : DeliveryFilter.values.byName(json['delivery'] as String),
    );
  }

  final String query;
  final int? categoryId;

  /// For the chip label only; not sent.
  final String? categoryName;
  final Set<String> audiences;
  final Set<int> sizeValueIds;
  final bool mySizes;
  final Set<int> materialIds;
  final Set<int> brandIds;
  final bool localBrandsOnly;
  final Set<ItemCondition> conditions;
  final Set<int> colorIds;
  final Set<DealType> dealTypes;
  final int? priceMinMinor;
  final int? priceMaxMinor;

  /// Null with no [cityId] = anywhere.
  final double? radiusKm;

  /// "Same city" instead of a radius.
  final int? cityId;
  final DeliveryFilter? delivery;

  /// Filters that narrow results (the query and distance are shown separately).
  int get activeCount => [
    categoryId != null,
    audiences.isNotEmpty,
    sizeValueIds.isNotEmpty || mySizes,
    materialIds.isNotEmpty,
    brandIds.isNotEmpty || localBrandsOnly,
    conditions.isNotEmpty,
    colorIds.isNotEmpty,
    dealTypes.isNotEmpty,
    priceMinMinor != null || priceMaxMinor != null,
    delivery != null,
  ].where((on) => on).length;

  /// Query parameters, with the searcher's point when distance matters.
  Map<String, dynamic> toQuery({GeoPoint? near, bool includeRadius = true}) => {
    if (query.trim().isNotEmpty) 'q': query.trim(),
    'category_id': ?categoryId,
    if (audiences.isNotEmpty) 'audience[]': audiences.toList(),
    if (sizeValueIds.isNotEmpty) 'size_value_ids[]': sizeValueIds.toList(),
    if (mySizes) 'my_sizes': 1,
    if (materialIds.isNotEmpty) 'material_ids[]': materialIds.toList(),
    if (brandIds.isNotEmpty) 'brand_ids[]': brandIds.toList(),
    if (localBrandsOnly) 'local_brands_only': 1,
    if (conditions.isNotEmpty) 'condition[]': conditions.map(enumToApi).toList(),
    if (colorIds.isNotEmpty) 'color_ids[]': colorIds.toList(),
    if (dealTypes.isNotEmpty) 'deal_type[]': dealTypes.map(enumToApi).toList(),
    'price_min': ?priceMinMinor,
    'price_max': ?priceMaxMinor,
    'city_id': ?cityId,
    if (delivery != null) 'delivery': delivery!.name,
    if (near != null) ...{'lat': near.latitude, 'lng': near.longitude},
    if (near != null && includeRadius && radiusKm != null && cityId == null) 'radius_km': radiusKm,
  };

  /// JSON body for saved searches (plain keys, no `[]`).
  Map<String, dynamic> toSavedJson() => {
    for (final entry in toQuery().entries) entry.key.replaceAll('[]', ''): entry.value,
    'radius_km': ?radiusKm,
  };

  SearchFilters copyWith({
    String? query,
    int? categoryId,
    String? categoryName,
    bool clearCategory = false,
    Set<String>? audiences,
    Set<int>? sizeValueIds,
    bool? mySizes,
    Set<int>? materialIds,
    Set<int>? brandIds,
    bool? localBrandsOnly,
    Set<ItemCondition>? conditions,
    Set<int>? colorIds,
    Set<DealType>? dealTypes,
    int? priceMinMinor,
    int? priceMaxMinor,
    bool clearPrice = false,
    double? radiusKm,
    int? cityId,
    bool clearDistance = false,
    DeliveryFilter? delivery,
    bool clearDelivery = false,
  }) => SearchFilters(
    query: query ?? this.query,
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    categoryName: clearCategory ? null : (categoryName ?? this.categoryName),
    audiences: audiences ?? this.audiences,
    sizeValueIds: sizeValueIds ?? this.sizeValueIds,
    mySizes: mySizes ?? this.mySizes,
    materialIds: materialIds ?? this.materialIds,
    brandIds: brandIds ?? this.brandIds,
    localBrandsOnly: localBrandsOnly ?? this.localBrandsOnly,
    conditions: conditions ?? this.conditions,
    colorIds: colorIds ?? this.colorIds,
    dealTypes: dealTypes ?? this.dealTypes,
    priceMinMinor: clearPrice ? null : (priceMinMinor ?? this.priceMinMinor),
    priceMaxMinor: clearPrice ? null : (priceMaxMinor ?? this.priceMaxMinor),
    radiusKm: clearDistance ? null : (radiusKm ?? this.radiusKm),
    cityId: clearDistance ? null : (cityId ?? this.cityId),
    delivery: clearDelivery ? null : (delivery ?? this.delivery),
  );

  /// Clears everything except the text query and distance.
  SearchFilters cleared() => SearchFilters(query: query, radiusKm: radiusKm, cityId: cityId);

  @override
  List<Object?> get props => [
    query,
    categoryId,
    audiences,
    sizeValueIds,
    mySizes,
    materialIds,
    brandIds,
    localBrandsOnly,
    conditions,
    colorIds,
    dealTypes,
    priceMinMinor,
    priceMaxMinor,
    radiusKm,
    cityId,
    delivery,
  ];
}

/// An item on the map, at its approximate point.
class MapMarkerItem extends Equatable {
  const MapMarkerItem({
    required this.id,
    required this.point,
    this.title,
    this.dealType,
    this.price,
    this.coverUrl,
  });

  final String id;
  final GeoPoint point;
  final String? title;
  final DealType? dealType;
  final Money? price;
  final String? coverUrl;

  @override
  List<Object?> get props => [id, point, title, dealType, price, coverUrl];
}

/// Whether a search suggestion is a brand or a kind of clothing.
enum SuggestionType { category, brand }

/// A suggestion while typing in the search field.
class SearchSuggestion extends Equatable {
  const SearchSuggestion({required this.type, required this.id, required this.label});

  final SuggestionType type;
  final int id;
  final String label;

  @override
  List<Object?> get props => [type, id, label];
}

/// Filters the member kept, with or without alerts for new items.
class SavedSearch extends Equatable {
  const SavedSearch({
    required this.id,
    required this.name,
    required this.filters,
    required this.alertEnabled,
  });

  final String id;
  final String name;
  final SearchFilters filters;
  final bool alertEnabled;

  @override
  List<Object?> get props => [id, name, filters, alertEnabled];
}

String sortToApi(ItemSort sort) => enumToApi(sort);
