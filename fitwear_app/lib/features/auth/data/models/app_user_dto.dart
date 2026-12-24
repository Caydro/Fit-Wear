import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:json_annotation/json_annotation.dart';

part 'app_user_dto.g.dart';

/// The signed-in member as the API sends it.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class AppUserDto {
  const AppUserDto({
    required this.id,
    required this.isPhoneVerified,
    required this.isEmailVerified,
    required this.hasPassword,
    required this.hasAcceptedTerms,
    required this.isProfileComplete,
    required this.locale,
    this.name,
    this.email,
    this.phone,
    this.avatarUrl,
    this.bio,
    this.city,
    this.linkedProviders = const [],
  });

  factory AppUserDto.fromJson(Map<String, dynamic> json) => _$AppUserDtoFromJson(json);

  factory AppUserDto.fromDomain(AppUser user) => AppUserDto(
    id: user.id,
    name: user.name,
    email: user.email,
    phone: user.phone,
    avatarUrl: user.avatarUrl,
    bio: user.bio,
    city: user.city == null ? null : CityDto.fromDomain(user.city!),
    isPhoneVerified: user.isPhoneVerified,
    isEmailVerified: user.isEmailVerified,
    hasPassword: user.hasPassword,
    linkedProviders: user.linkedProviders,
    hasAcceptedTerms: user.hasAcceptedTerms,
    isProfileComplete: user.isProfileComplete,
    locale: user.locale,
  );

  final String id;
  final String? name;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String? bio;
  final CityDto? city;
  final bool isPhoneVerified;
  final bool isEmailVerified;
  final bool hasPassword;
  final List<String> linkedProviders;
  final bool hasAcceptedTerms;
  final bool isProfileComplete;
  final String locale;

  Map<String, dynamic> toJson() => _$AppUserDtoToJson(this);

  AppUser toDomain() => AppUser(
    id: id,
    name: name,
    email: email,
    phone: phone,
    avatarUrl: avatarUrl,
    bio: bio,
    city: city?.toDomain(),
    isPhoneVerified: isPhoneVerified,
    isEmailVerified: isEmailVerified,
    hasPassword: hasPassword,
    linkedProviders: linkedProviders,
    hasAcceptedTerms: hasAcceptedTerms,
    isProfileComplete: isProfileComplete,
    locale: locale,
  );
}

/// A city as the API sends it; also used to save the home city on the phone.
@JsonSerializable(fieldRename: FieldRename.snake)
class CityDto {
  const CityDto({
    required this.id,
    required this.slug,
    required this.name,
    required this.governorate,
    required this.latitude,
    required this.longitude,
  });

  factory CityDto.fromJson(Map<String, dynamic> json) => _$CityDtoFromJson(json);

  factory CityDto.fromDomain(CityRef city) => CityDto(
    id: city.id,
    slug: city.slug,
    name: city.name,
    governorate: city.governorate,
    latitude: city.latitude,
    longitude: city.longitude,
  );

  final int id;
  final String slug;
  final String name;
  final String governorate;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => _$CityDtoToJson(this);

  CityRef toDomain() => CityRef(
    id: id,
    slug: slug,
    name: name,
    governorate: governorate,
    latitude: latitude,
    longitude: longitude,
  );
}
