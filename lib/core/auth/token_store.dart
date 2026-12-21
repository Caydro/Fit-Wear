import 'dart:async';

import 'package:fit_wear/core/auth/auth_tokens.dart';
import 'package:fit_wear/core/storage/secure_store.dart';
import 'package:injectable/injectable.dart';

/// Holds the session tokens: in memory for speed, in secure storage for
/// persistence. Never log or print token values.
@lazySingleton
class TokenStore {
  TokenStore(this._secureStore);

  static const _accessKey = 'auth.access_token';
  static const _expiresKey = 'auth.access_expires_at';
  static const _refreshKey = 'auth.refresh_token';

  final SecureStore _secureStore;
  final _sessionExpired = StreamController<void>.broadcast();

  AuthTokens? _cached;
  bool _loaded = false;

  /// Fires when the session ends without the user asking (refresh rejected).
  Stream<void> get onSessionExpired => _sessionExpired.stream;

  Future<AuthTokens?> read() async {
    if (_loaded) return _cached;
    final access = await _secureStore.read(_accessKey);
    final expires = await _secureStore.read(_expiresKey);
    final refresh = await _secureStore.read(_refreshKey);
    final expiresAt = expires == null ? null : DateTime.tryParse(expires);
    _cached = (access != null && refresh != null && expiresAt != null)
        ? AuthTokens(accessToken: access, accessTokenExpiresAt: expiresAt, refreshToken: refresh)
        : null;
    _loaded = true;
    return _cached;
  }

  Future<void> save(AuthTokens tokens) async {
    _cached = tokens;
    _loaded = true;
    await _secureStore.write(_accessKey, tokens.accessToken);
    await _secureStore.write(_expiresKey, tokens.accessTokenExpiresAt.toIso8601String());
    await _secureStore.write(_refreshKey, tokens.refreshToken);
  }

  Future<void> clear() async {
    _cached = null;
    _loaded = true;
    await _secureStore.delete(_accessKey);
    await _secureStore.delete(_expiresKey);
    await _secureStore.delete(_refreshKey);
  }

  /// Clears tokens and tells listeners (the router) to show sign-in.
  Future<void> expireSession() async {
    await clear();
    _sessionExpired.add(null);
  }

  @disposeMethod
  Future<void> dispose() => _sessionExpired.close();
}
