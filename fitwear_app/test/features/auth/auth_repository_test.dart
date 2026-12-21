import 'package:dio/dio.dart';
import 'package:fit_wear/core/auth/token_store.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/services/crash_reporter.dart';
import 'package:fit_wear/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:fit_wear/features/auth/data/services/auth_api_service.dart';
import 'package:fit_wear/features/auth/data/services/social_sign_in_service.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';
import '../../helpers/memory_secure_store.dart';

class _MockApi extends Mock implements AuthApiService;

class _MockSocial extends Mock implements SocialSignInService;

DioException _status(int code) {
  final options = RequestOptions(path: '/me');
  return DioException.badResponse(
    statusCode: code,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: code, data: const {'message': 'x'}),
  );
}

void main() {
  late _MockApi api;
  late _MockSocial social;
  late MemorySecureStore secure;
  late TokenStore tokens;
  late AuthRepositoryImpl repository;

  setUp(() {
    api = _MockApi();
    social = _MockSocial();
    secure = MemorySecureStore();
    tokens = TokenStore(secure);
    repository = AuthRepositoryImpl(
      api,
      social,
      tokens,
      secure,
      ErrorMapper(const DebugLogCrashReporter()),
    );
  });

  test('verifying a code stores tokens and announces the member', () async {
    when(() => api.verifyOtp(any(), any(), any())).thenAnswer(
      (_) async => {'user': userJson(complete: false), 'tokens': tokensJson(), 'is_new_user': true},
    );
    final announced = expectLater(repository.userChanges, emits(isA<AppUser>()));

    final result = await repository.verifyOtp('+201001234567', '123456');

    expect(result.valueOrNull!.isNewUser, isTrue);
    expect(result.valueOrNull!.user.isProfileComplete, isFalse);
    expect((await tokens.read())!.accessToken, 'access');
    await announced;
  });

  test('restoring without tokens is a guest session', () async {
    expect(await repository.restoreSession(), isA<Ok<AppUser?>>());
    expect(repository.currentUser, isNull);
    verifyNever(() => api.me());
  });

  test('a rejected session on restore signs out', () async {
    await _signedIn(api, repository);
    when(() => api.me()).thenThrow(_status(401));

    await repository.restoreSession();

    expect(repository.currentUser, isNull);
    expect(await tokens.read(), isNull);
  });

  test('offline restore keeps the cached member', () async {
    await _signedIn(api, repository);
    when(
      () => api.me(),
    ).thenThrow(DioException.connectionError(requestOptions: RequestOptions(), reason: 'offline'));

    final fresh = AuthRepositoryImpl(
      api,
      social,
      tokens,
      secure,
      ErrorMapper(const DebugLogCrashReporter()),
    );
    await fresh.restoreSession();

    expect(fresh.currentUser?.name, 'Mona');
  });

  test('sign out works even when the API is unreachable', () async {
    await _signedIn(api, repository);
    when(
      () => api.logout(),
    ).thenThrow(DioException.connectionError(requestOptions: RequestOptions(), reason: 'offline'));

    await repository.signOut();

    expect(repository.currentUser, isNull);
    expect(await tokens.read(), isNull);
  });

  test('closing the Google sheet is a quiet cancel', () async {
    when(() => social.signIn(SocialProvider.google)).thenThrow(const SocialSignInCancelled());

    final result = await repository.socialSignIn(SocialProvider.google);

    expect(result.failureOrNull, isA<CancelledFailure>());
    verifyNever(
      () => api.social(
        provider: any(named: 'provider'),
        idToken: any(named: 'idToken'),
        device: any(named: 'device'),
      ),
    );
  });

  test('an Apple credential is sent with its nonce and name', () async {
    when(() => social.signIn(SocialProvider.apple)).thenAnswer(
      (_) async => const SocialCredential(
        provider: SocialProvider.apple,
        idToken: 'jwt',
        nonce: 'n',
        name: 'Omar',
      ),
    );
    when(
      () => api.social(
        provider: any(named: 'provider'),
        idToken: any(named: 'idToken'),
        device: any(named: 'device'),
        nonce: any(named: 'nonce'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async => {'user': userJson(), 'tokens': tokensJson(), 'is_new_user': true});

    await repository.socialSignIn(SocialProvider.apple);

    verify(
      () => api.social(
        provider: 'apple',
        idToken: 'jwt',
        device: any(named: 'device'),
        nonce: 'n',
        name: 'Omar',
      ),
    ).called(1);
  });

  test('an expired session from the token layer signs the member out', () async {
    await _signedIn(api, repository);
    final signedOut = expectLater(repository.userChanges, emits(isNull));

    await tokens.expireSession();

    await signedOut;
    expect(repository.currentUser, isNull);
  });
}

Future<AppUser> _signedIn(_MockApi api, AuthRepositoryImpl repository) async {
  when(() => api.login(any(), any(), any()))
      .thenAnswer((_) async => {'user': userJson(), 'tokens': tokensJson(), 'is_new_user': false});
  final result = await repository.login('mona@example.com', 'secret123');
  return result.valueOrNull!.user;
}
