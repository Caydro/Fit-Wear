import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

/// Where one photo is on its way to the server.
enum PhotoUploadState { uploading, uploaded, failed }

/// A photo in the editor: a local file being uploaded, or one already on the server.
class DraftPhoto extends Equatable {
  const DraftPhoto({
    required this.key,
    this.localPath,
    this.remote,
    this.state = PhotoUploadState.uploaded,
    this.progress = 1,
  });

  /// Stable key for reordering and widget identity.
  final String key;
  final String? localPath;
  final ItemPhoto? remote;
  final PhotoUploadState state;
  final double progress;

  bool get isUploaded => state == PhotoUploadState.uploaded && remote != null;

  DraftPhoto copyWith({ItemPhoto? remote, PhotoUploadState? state, double? progress}) => DraftPhoto(
    key: key,
    localPath: localPath,
    remote: remote ?? this.remote,
    state: state ?? this.state,
    progress: progress ?? this.progress,
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'local_path': localPath,
    if (remote != null)
      'remote': {
        'id': remote!.id,
        'thumb_url': remote!.thumbUrl,
        'medium_url': remote!.mediumUrl,
        'large_url': remote!.largeUrl,
      },
  };

  static DraftPhoto? fromJson(Map<String, dynamic> json) {
    final remote = json['remote'] as Map<String, dynamic>?;
    // A photo that never finished uploading before the app closed is dropped;
    // the member re-adds it (the local cache file may be gone).
    if (remote == null) return null;
    return DraftPhoto(
      key: json['key'] as String,
      localPath: json['local_path'] as String?,
      remote: ItemPhoto(
        id: (remote['id'] as num).toInt(),
        thumbUrl: remote['thumb_url'] as String,
        mediumUrl: remote['medium_url'] as String,
        largeUrl: remote['large_url'] as String,
      ),
    );
  }

  @override
  List<Object?> get props => [key, localPath, remote, state, progress];
}

/// Everything the add/edit form holds. Saved on the device after every change
/// so nothing is lost if the app closes, and sent to the server step by step.
class ListingDraft extends Equatable {
  const ListingDraft({
    this.serverId,
    this.photos = const [],
    this.title = '',
    this.description = '',
    this.audience,
    this.categoryId,
    this.brandId,
    this.brandName,
    this.brandOther = '',
    this.materialIds = const [],
    this.materialOther = '',
    this.colorIds = const [],
    this.tagIds = const [],
    this.condition,
    this.sizeValueId,
    this.measurements = const {},
    this.dealType,
    this.priceMinor,
    this.negotiable = false,
    this.allowCashMeetup = true,
    this.wantedText = '',
    this.wantedCategoryIds = const [],
    this.wantedSizeValueIds = const [],
    this.latitude,
    this.longitude,
    this.area,
    this.cityName,
    this.deliveryMeetup = true,
    this.deliveryShipping = false,
    this.shippingPaidBy,
  });
  factory ListingDraft.fromJson(Map<String, dynamic> json) {
    List<int> ints(Object? value) => [
      for (final v in (value as List?) ?? const []) (v as num).toInt(),
    ];
    return ListingDraft(
      serverId: json['server_id'] as String?,
      photos: [
        for (final photo in (json['photos'] as List?) ?? const [])
          ?DraftPhoto.fromJson(photo as Map<String, dynamic>),
      ],
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      audience: json['audience'] as String?,
      categoryId: (json['category_id'] as num?)?.toInt(),
      brandId: (json['brand_id'] as num?)?.toInt(),
      brandName: json['brand_name'] as String?,
      brandOther: json['brand_other'] as String? ?? '',
      materialIds: ints(json['material_ids']),
      materialOther: json['material_other'] as String? ?? '',
      colorIds: ints(json['color_ids']),
      tagIds: ints(json['tag_ids']),
      condition: enumFromApi(ItemCondition.values, json['condition']),
      sizeValueId: (json['size_value_id'] as num?)?.toInt(),
      measurements: {
        for (final entry in ((json['measurements'] as Map?) ?? const {}).entries)
          '${entry.key}': (entry.value as num).toInt(),
      },
      dealType: enumFromApi(DealType.values, json['deal_type']),
      priceMinor: (json['price_minor'] as num?)?.toInt(),
      negotiable: json['negotiable'] as bool? ?? false,
      allowCashMeetup: json['allow_cash_meetup'] as bool? ?? true,
      wantedText: json['wanted_text'] as String? ?? '',
      wantedCategoryIds: ints(json['wanted_category_ids']),
      wantedSizeValueIds: ints(json['wanted_size_value_ids']),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      area: json['area'] as String?,
      cityName: json['city_name'] as String?,
      deliveryMeetup: json['delivery_meetup'] as bool? ?? true,
      deliveryShipping: json['delivery_shipping'] as bool? ?? false,
      shippingPaidBy: enumFromApi(ShippingPayer.values, json['shipping_paid_by']),
    );
  }

  factory ListingDraft.fromDetails(ItemDetails item) => ListingDraft(
    serverId: item.id,
    photos: [for (final photo in item.photos) DraftPhoto(key: 'p${photo.id}', remote: photo)],
    title: item.title ?? '',
    description: item.description ?? '',
    audience: item.audience,
    categoryId: item.categoryId,
    brandId: item.brandId,
    brandName: item.brandName,
    brandOther: item.brandOther ?? '',
    materialIds: [for (final m in item.materials) m.id],
    materialOther: item.materialOther ?? '',
    colorIds: item.colorIds,
    tagIds: [for (final t in item.tags) t.id],
    condition: item.condition,
    sizeValueId: item.sizeValueId,
    measurements: item.measurements,
    dealType: item.dealType,
    priceMinor: item.price?.amountMinor,
    negotiable: item.negotiable,
    allowCashMeetup: item.allowCashMeetup,
    wantedText: item.wantedText ?? '',
    wantedCategoryIds: [for (final c in item.wantedCategories) c.id],
    wantedSizeValueIds: [for (final s in item.wantedSizes) s.id],
    latitude: item.exactLatitude,
    longitude: item.exactLongitude,
    area: item.area,
    cityName: item.city,
    deliveryMeetup: item.deliveryMeetup,
    deliveryShipping: item.deliveryShipping,
    shippingPaidBy: item.shippingPaidBy,
  );

  final String? serverId;
  final List<DraftPhoto> photos;
  final String title;
  final String description;
  final String? audience;
  final int? categoryId;
  final int? brandId;
  final String? brandName;
  final String brandOther;
  final List<int> materialIds;
  final String materialOther;
  final List<int> colorIds;
  final List<int> tagIds;
  final ItemCondition? condition;
  final int? sizeValueId;

  /// Millimetres, keyed chest, waist, length, sleeve, inseam, foot_length.
  final Map<String, int> measurements;
  final DealType? dealType;
  final int? priceMinor;
  final bool negotiable;
  final bool allowCashMeetup;
  final String wantedText;
  final List<int> wantedCategoryIds;
  final List<int> wantedSizeValueIds;
  final double? latitude;
  final double? longitude;
  final String? area;
  final String? cityName;
  final bool deliveryMeetup;
  final bool deliveryShipping;
  final ShippingPayer? shippingPaidBy;

  bool get hasLocation => latitude != null && longitude != null;
  bool get isEmpty => this == const ListingDraft();

  ListingDraft copyWith({
    String? serverId,
    List<DraftPhoto>? photos,
    String? title,
    String? description,
    String? audience,
    int? categoryId,
    bool clearCategory = false,
    int? brandId,
    String? brandName,
    bool clearBrand = false,
    String? brandOther,
    List<int>? materialIds,
    String? materialOther,
    List<int>? colorIds,
    List<int>? tagIds,
    ItemCondition? condition,
    int? sizeValueId,
    bool clearSize = false,
    Map<String, int>? measurements,
    DealType? dealType,
    int? priceMinor,
    bool clearPrice = false,
    bool? negotiable,
    bool? allowCashMeetup,
    String? wantedText,
    List<int>? wantedCategoryIds,
    List<int>? wantedSizeValueIds,
    double? latitude,
    double? longitude,
    String? area,
    String? cityName,
    bool? deliveryMeetup,
    bool? deliveryShipping,
    ShippingPayer? shippingPaidBy,
  }) => ListingDraft(
    serverId: serverId ?? this.serverId,
    photos: photos ?? this.photos,
    title: title ?? this.title,
    description: description ?? this.description,
    audience: audience ?? this.audience,
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    brandId: clearBrand ? null : (brandId ?? this.brandId),
    brandName: clearBrand ? null : (brandName ?? this.brandName),
    brandOther: brandOther ?? this.brandOther,
    materialIds: materialIds ?? this.materialIds,
    materialOther: materialOther ?? this.materialOther,
    colorIds: colorIds ?? this.colorIds,
    tagIds: tagIds ?? this.tagIds,
    condition: condition ?? this.condition,
    sizeValueId: clearSize ? null : (sizeValueId ?? this.sizeValueId),
    measurements: measurements ?? this.measurements,
    dealType: dealType ?? this.dealType,
    priceMinor: clearPrice ? null : (priceMinor ?? this.priceMinor),
    negotiable: negotiable ?? this.negotiable,
    allowCashMeetup: allowCashMeetup ?? this.allowCashMeetup,
    wantedText: wantedText ?? this.wantedText,
    wantedCategoryIds: wantedCategoryIds ?? this.wantedCategoryIds,
    wantedSizeValueIds: wantedSizeValueIds ?? this.wantedSizeValueIds,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    area: area ?? this.area,
    cityName: cityName ?? this.cityName,
    deliveryMeetup: deliveryMeetup ?? this.deliveryMeetup,
    deliveryShipping: deliveryShipping ?? this.deliveryShipping,
    shippingPaidBy: shippingPaidBy ?? this.shippingPaidBy,
  );

  /// Body for POST/PUT /items. Empty strings are sent as null.
  Map<String, dynamic> toApi() {
    String? text(String value) => value.trim().isEmpty ? null : value.trim();
    return {
      'title': text(title),
      'description': text(description),
      'audience': audience,
      'category_id': categoryId,
      'brand_id': brandId,
      'brand_other': brandId == null ? text(brandOther) : null,
      'material_ids': materialIds,
      'material_other': text(materialOther),
      'color_ids': colorIds,
      'tag_ids': tagIds,
      'condition': condition == null ? null : enumToApi(condition!),
      'size_value_id': sizeValueId,
      'measurements': measurements.isEmpty ? null : measurements,
      'deal_type': dealType == null ? null : enumToApi(dealType!),
      'price_minor': priceMinor,
      'negotiable': negotiable,
      'allow_cash_meetup': allowCashMeetup,
      'wanted_text': text(wantedText),
      'wanted_category_ids': wantedCategoryIds,
      'wanted_size_value_ids': wantedSizeValueIds,
      'latitude': latitude,
      'longitude': longitude,
      'area': area,
      'delivery_meetup': deliveryMeetup,
      'delivery_shipping': deliveryShipping,
      'shipping_paid_by': shippingPaidBy == null ? null : enumToApi(shippingPaidBy!),
    };
  }

  Map<String, dynamic> toJson() => {
    'server_id': serverId,
    'photos': [for (final photo in photos) photo.toJson()],
    'brand_name': brandName,
    'city_name': cityName,
    ...toApi(),
    'title': title,
    'description': description,
    'brand_other': brandOther,
    'material_other': materialOther,
    'wanted_text': wantedText,
  };

  @override
  List<Object?> get props => [
    serverId,
    photos,
    title,
    description,
    audience,
    categoryId,
    brandId,
    brandName,
    brandOther,
    materialIds,
    materialOther,
    colorIds,
    tagIds,
    condition,
    sizeValueId,
    measurements,
    dealType,
    priceMinor,
    negotiable,
    allowCashMeetup,
    wantedText,
    wantedCategoryIds,
    wantedSizeValueIds,
    latitude,
    longitude,
    area,
    cityName,
    deliveryMeetup,
    deliveryShipping,
    shippingPaidBy,
  ];
}
