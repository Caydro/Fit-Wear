import 'package:equatable/equatable.dart';

/// The access token (short-lived) and the refresh token that replaces it.
class AuthTokens extends Equatable {
  const AuthTokens({
    required this.accessToken,
    required this.accessTokenExpiresAt,
    required this.refreshToken,
  });

  /// Parses the `tokens` object returned by sign-in and refresh endpoints.
  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
    accessToken: json['access_token'] as String,
    accessTokenExpiresAt: DateTime.parse(json['expires_at'] as String),
    refreshToken: json['refresh_token'] as String,
  );

  final String accessToken;
  final DateTime accessTokenExpiresAt;
  final String refreshToken;

  bool expiresWithin(Duration margin, DateTime now) =>
      !accessTokenExpiresAt.isAfter(now.add(margin));

  @override
  List<Object?> get props => [accessToken, accessTokenExpiresAt, refreshToken];
}
