// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppUserDto _$AppUserDtoFromJson(Map<String, dynamic> json) => AppUserDto(
  id: json['id'] as String,
  isPhoneVerified: json['is_phone_verified'] as bool,
  isEmailVerified: json['is_email_verified'] as bool,
  hasPassword: json['has_password'] as bool,
  hasAcceptedTerms: json['has_accepted_terms'] as bool,
  isProfileComplete: json['is_profile_complete'] as bool,
  locale: json['locale'] as String,
  name: json['name'] as String?,
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  bio: json['bio'] as String?,
  city: json['city'] == null ? null : CityDto.fromJson(json['city'] as Map<String, dynamic>),
  linkedProviders:
      (json['linked_providers'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
);

Map<String, dynamic> _$AppUserDtoToJson(AppUserDto instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'avatar_url': instance.avatarUrl,
  'bio': instance.bio,
  'city': instance.city?.toJson(),
  'is_phone_verified': instance.isPhoneVerified,
  'is_email_verified': instance.isEmailVerified,
  'has_password': instance.hasPassword,
  'linked_providers': instance.linkedProviders,
  'has_accepted_terms': instance.hasAcceptedTerms,
  'is_profile_complete': instance.isProfileComplete,
  'locale': instance.locale,
};

CityDto _$CityDtoFromJson(Map<String, dynamic> json) => CityDto(
  id: (json['id'] as num).toInt(),
  slug: json['slug'] as String,
  name: json['name'] as String,
  governorate: json['governorate'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$CityDtoToJson(CityDto instance) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'name': instance.name,
  'governorate': instance.governorate,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};
