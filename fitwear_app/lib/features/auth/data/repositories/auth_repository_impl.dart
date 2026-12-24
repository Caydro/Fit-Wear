import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:fit_wear/core/auth/auth_tokens.dart';
import 'package:fit_wear/core/auth/token_store.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/storage/secure_store.dart';
import 'package:fit_wear/features/auth/data/models/app_user_dto.dart';
import 'package:fit_wear/features/auth/data/services/auth_api_service.dart';
import 'package:fit_wear/features/auth/data/services/social_sign_in_service.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:injectable/injectable.dart';

/// Signs members in and out and keeps the current member for the whole app.
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl with RepositoryGuard implements AuthRepository {
  AuthRepositoryImpl(this._api, this._social, this._tokens, this._secureStore, this.errorMapper) {
    _expirySubscription = _tokens.onSessionExpired.listen((_) => _setUser(null));
  }

  // The member's own profile includes phone and email, so the cache lives in secure storage.
  static const _userCacheKey = 'auth.user';

  final AuthApiService _api;
  final SocialSignInService _social;
  final TokenStore _tokens;
  final SecureStore _secureStore;
  late final StreamSubscription<void> _expirySubscription;

  @override
  final ErrorMapper errorMapper;

  final _userController = StreamController<AppUser?>.broadcast();
  AppUser? _user;

  static String get _deviceName => 'FitWear ${Platform.operatingSystem}';

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> get userChanges => _userController.stream;

  @override
  Future<Result<AppUser?>> restoreSession() async {
    if (await _tokens.read() == null) {
      await _setUser(null);
      return const Ok(null);
    }
    final fresh = await guard(() async => AppUserDto.fromJson(await _api.me()));
    switch (fresh) {
      case Ok(:final value):
        await _setUser(value.toDomain());
        return Ok(_user);
      case Err(failure: UnauthorizedFailure() || ForbiddenFailure()):
        await _tokens.clear();
        await _setUser(null);
        return const Ok(null);
      case Err():
        // Offline or server trouble: open with the cached member.
        await _setUser(await _readCachedUser(), persist: false);
        return Ok(_user);
    }
  }

  @override
  Future<Result<OtpSent>> sendOtp(String phone) => guard(() async {
    final data = await _api.sendOtp(phone);
    return OtpSent(
      expiresIn: Duration(seconds: (data['expires_in'] as num).toInt()),
      resendIn: Duration(seconds: (data['resend_in'] as num).toInt()),
    );
  });

  @override
  Future<Result<SignInResult>> verifyOtp(String phone, String code) =>
      _signIn(() => _api.verifyOtp(phone, code, _deviceName));

  @override
  Future<Result<SignInResult>> register({
    required String name,
    required String email,
    required String password,
    required String idempotencyKey,
  }) => _signIn(
    () => _api.register(
      name: name,
      email: email,
      password: password,
      device: _deviceName,
      idempotencyKey: idempotencyKey,
    ),
  );

  @override
  Future<Result<SignInResult>> login(String email, String password) =>
      _signIn(() => _api.login(email, password, _deviceName));

  @override
  bool isSocialAvailable(SocialProvider provider) => _social.isAvailable(provider);

  @override
  Future<Result<SignInResult>> socialSignIn(SocialProvider provider) async {
    final SocialCredential credential;
    try {
      credential = await _social.signIn(provider);
    } on SocialSignInCancelled {
      return const Err(CancelledFailure());
    } on Object catch (error, stack) {
      return Err(errorMapper.map(error, stack));
    }
    return await _signIn(
      () => _api.social(
        provider: credential.provider.name,
        idToken: credential.idToken,
        nonce: credential.nonce,
        name: credential.name,
        device: _deviceName,
      ),
    );
  }

  @override
  Future<Result<void>> forgotPassword(String email) => guard(() => _api.forgotPassword(email));

  @override
  Future<Result<SignInResult>> resetPassword({
    required String email,
    required String code,
    required String password,
  }) => _signIn(
    () => _api.resetPassword(email: email, code: code, password: password, device: _deviceName),
  );

  @override
  Future<Result<AppUser>> refreshUser() => guard(() async {
    final dto = AppUserDto.fromJson(await _api.me());
    await _setUser(dto.toDomain());
    return _user!;
  });

  @override
  Future<void> updateUser(AppUser user) => _setUser(user);

  @override
  Future<void> signOut() async {
    // Best effort: the local sign-out must not depend on the network.
    await guard(_api.logout);
    await _tokens.clear();
    await _setUser(null);
  }

  Future<Result<SignInResult>> _signIn(Future<Map<String, dynamic>> Function() call) =>
      guard(() async {
        final data = await call();
        await _tokens.save(AuthTokens.fromJson(data['tokens'] as Map<String, dynamic>));
        final dto = AppUserDto.fromJson(data['user'] as Map<String, dynamic>);
        await _setUser(dto.toDomain());
        return SignInResult(user: _user!, isNewUser: data['is_new_user'] == true);
      });

  Future<void> _setUser(AppUser? user, {bool persist = true}) async {
    _user = user;
    _userController.add(user);
    if (!persist) return;
    if (user == null) {
      await _secureStore.delete(_userCacheKey);
    } else {
      await _secureStore.write(_userCacheKey, jsonEncode(AppUserDto.fromDomain(user).toJson()));
    }
  }

  Future<AppUser?> _readCachedUser() async {
    final raw = await _secureStore.read(_userCacheKey);
    if (raw == null) return null;
    try {
      return AppUserDto.fromJson(jsonDecode(raw) as Map<String, dynamic>).toDomain();
    } on Object {
      return null;
    }
  }

  /// Lives for the whole app; used by tests to tear down.
  Future<void> dispose() async {
    await _expirySubscription.cancel();
    await _userController.close();
  }
}
