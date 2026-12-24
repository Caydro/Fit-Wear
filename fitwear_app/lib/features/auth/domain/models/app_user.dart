import 'package:equatable/equatable.dart';

/// A city with its name in the app's language.
class CityRef extends Equatable {
  const CityRef({
    required this.id,
    required this.slug,
    required this.name,
    required this.governorate,
    required this.latitude,
    required this.longitude,
  });

  final int id;
  final String slug;
  final String name;
  final String governorate;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [id, slug, name, governorate, latitude, longitude];
}

/// The signed-in member's own account.
class AppUser extends Equatable {
  const AppUser({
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

  final String id;
  final String? name;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String? bio;
  final CityRef? city;
  final bool isPhoneVerified;
  final bool isEmailVerified;
  final bool hasPassword;
  final List<String> linkedProviders;
  final bool hasAcceptedTerms;
  final bool isProfileComplete;
  final String locale;

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phone,
    avatarUrl,
    bio,
    city,
    isPhoneVerified,
    isEmailVerified,
    hasPassword,
    linkedProviders,
    hasAcceptedTerms,
    isProfileComplete,
    locale,
  ];
}

/// Result of any sign-in: the member, and whether the account was just created.
class SignInResult extends Equatable {
  const SignInResult({required this.user, required this.isNewUser});

  final AppUser user;
  final bool isNewUser;

  @override
  List<Object?> get props => [user, isNewUser];
}

/// Services a member can sign in with.
enum SocialProvider { google, apple }
