import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';

/// A code is on its way: how long it lasts and when another can be sent.
class OtpSent {
  const OtpSent({required this.expiresIn, required this.resendIn});

  final Duration expiresIn;
  final Duration resendIn;
}

/// Source of truth for "who is signed in". ViewModels listen to [userChanges].
abstract interface class AuthRepository {
  AppUser? get currentUser;
  Stream<AppUser?> get userChanges;

  /// At startup: loads the member if a session exists. A network failure keeps
  /// the cached member so the app still opens offline.
  Future<Result<AppUser?>> restoreSession();

  Future<Result<OtpSent>> sendOtp(String phone);
  Future<Result<SignInResult>> verifyOtp(String phone, String code);
  Future<Result<SignInResult>> register({
    required String name,
    required String email,
    required String password,
    required String idempotencyKey,
  });
  Future<Result<SignInResult>> login(String email, String password);
  Future<Result<SignInResult>> socialSignIn(SocialProvider provider);
  bool isSocialAvailable(SocialProvider provider);
  Future<Result<void>> forgotPassword(String email);
  Future<Result<SignInResult>> resetPassword({
    required String email,
    required String code,
    required String password,
  });
  Future<Result<AppUser>> refreshUser();

  /// Profile screens call this after the API returns an updated member.
  Future<void> updateUser(AppUser user);
  Future<void> signOut();
}
