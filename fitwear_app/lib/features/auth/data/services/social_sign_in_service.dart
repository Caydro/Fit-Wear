import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// What the API needs to verify a social sign-in.
class SocialCredential {
  const SocialCredential({required this.provider, required this.idToken, this.nonce, this.name});

  final SocialProvider provider;
  final String idToken;

  /// Raw nonce (Apple); the provider embeds its SHA-256 in the token.
  final String? nonce;

  /// Apple returns the name only on the first sign-in, outside the token.
  final String? name;
}

/// The member closed the provider's sheet.
class SocialSignInCancelled implements Exception {
  const SocialSignInCancelled();
}

/// Wraps google_sign_in and sign_in_with_apple so they can be swapped or faked.
abstract interface class SocialSignInService {
  bool isAvailable(SocialProvider provider);
  Future<SocialCredential> signIn(SocialProvider provider);
}

/// Google and Apple sign-in through the phone's own dialogs.
@LazySingleton(as: SocialSignInService)
class PlatformSocialSignInService implements SocialSignInService {
  /// Google needs the backend's "web" OAuth client ID to issue an ID token.
  /// Passed at build time: --dart-define=GOOGLE_SERVER_CLIENT_ID=...
  static const _googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  bool _googleInitialized = false;

  @override
  bool isAvailable(SocialProvider provider) => switch (provider) {
    SocialProvider.google => _googleServerClientId.isNotEmpty,
    // Sign in with Apple on Android needs a web flow (Services ID); offered on iOS only.
    SocialProvider.apple => Platform.isIOS,
  };

  @override
  Future<SocialCredential> signIn(SocialProvider provider) => switch (provider) {
    SocialProvider.google => _google(),
    SocialProvider.apple => _apple(),
  };

  Future<SocialCredential> _google() async {
    final google = GoogleSignIn.instance;
    if (!_googleInitialized) {
      await google.initialize(serverClientId: _googleServerClientId);
      _googleInitialized = true;
    }
    try {
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw StateError('Google returned no ID token');
      return SocialCredential(provider: SocialProvider.google, idToken: idToken);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) throw const SocialSignInCancelled();
      rethrow;
    }
  }

  Future<SocialCredential> _apple() async {
    final rawNonce = _randomNonce();
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      );
      final token = credential.identityToken;
      if (token == null) throw StateError('Apple returned no identity token');
      final name = [
        credential.givenName,
        credential.familyName,
      ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');
      return SocialCredential(
        provider: SocialProvider.apple,
        idToken: token,
        nonce: rawNonce,
        name: name.isEmpty ? null : name,
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) throw const SocialSignInCancelled();
      rethrow;
    }
  }

  static String _randomNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }
}
