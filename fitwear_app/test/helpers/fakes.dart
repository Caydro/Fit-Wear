import 'package:fit_wear/features/auth/domain/models/app_user.dart';

AppUser testUser({
  String? name = 'Mona',
  bool complete = true,
  bool hasPassword = true,
  bool phoneVerified = true,
}) => AppUser(
  id: 'u1',
  name: name,
  phone: phoneVerified ? '+201001234567' : null,
  isPhoneVerified: phoneVerified,
  isEmailVerified: true,
  hasPassword: hasPassword,
  hasAcceptedTerms: complete,
  isProfileComplete: complete,
  locale: 'en',
);

Map<String, dynamic> userJson({bool complete = true}) => {
  'id': 'u1',
  'name': 'Mona',
  'email': 'mona@example.com',
  'phone': '+201001234567',
  'avatar_url': null,
  'bio': null,
  'city': null,
  'is_phone_verified': true,
  'is_email_verified': true,
  'is_id_verified': false,
  'has_password': true,
  'linked_providers': <String>[],
  'has_accepted_terms': complete,
  'is_profile_complete': complete,
  'locale': 'en',
  'status': 'active',
};

Map<String, dynamic> tokensJson() => {
  'token_type': 'Bearer',
  'access_token': 'access',
  'expires_in': 3600,
  'expires_at': DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
  'refresh_token': 'refresh',
  'refresh_expires_at': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
};
