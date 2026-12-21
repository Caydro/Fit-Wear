import 'package:bloc_test/bloc_test.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/services/app_info_service.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/onboarding/domain/models/app_config.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/app_config_repository.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/intro_state.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/intro_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockConfigRepository extends Mock implements AppConfigRepository;

class _MockAuth extends Mock implements AuthRepository;

class _MockOnboarding extends Mock implements OnboardingRepository;

class _MockAppInfo extends Mock implements AppInfoService;

AppConfig config({String minimum = '1.0.0', bool maintenance = false}) => AppConfig(
  currencyCode: 'EGP',
  currencyMinorUnit: 2,
  minimumVersions: {'android': minimum, 'ios': minimum},
  latestVersions: const {'android': '1.0.0', 'ios': '1.0.0'},
  storeUrls: const {
    'android': 'https://play.google.com/store/apps/details?id=app.fitwear',
    'ios': null,
  },
  maintenance: maintenance,
  featureFlags: const {},
  fees: const {},
  maxPhotos: 10,
  titleMinLength: 5,
  titleMaxLength: 80,
  descriptionMaxLength: 1000,
  pageSize: 20,
  distanceOptionsKm: const [1, 5, 10],
);

void main() {
  late _MockConfigRepository configRepository;
  late _MockAuth auth;
  late _MockOnboarding onboarding;
  late _MockAppInfo appInfo;

  setUp(() {
    configRepository = _MockConfigRepository();
    auth = _MockAuth();
    onboarding = _MockOnboarding();
    appInfo = _MockAppInfo();
    when(() => appInfo.version()).thenAnswer((_) async => '1.0.0');
    when(() => appInfo.platformKey).thenReturn('android');
    when(() => auth.restoreSession()).thenAnswer((_) async => const Ok(null));
    when(() => onboarding.isCompleted).thenReturn(true);
  });

  IntroViewModel build() => IntroViewModel(configRepository, auth, onboarding, appInfo);

  blocTest<IntroViewModel, IntroState>(
    'opens the app when config loads and the version is supported',
    setUp: () => when(() => configRepository.load()).thenAnswer((_) async => Ok(config())),
    build: build,
    act: (vm) => vm.start(),
    expect: () => [const IntroReady(hasSession: false)],
  );

  blocTest<IntroViewModel, IntroState>(
    'reports a restored session',
    setUp: () {
      when(() => configRepository.load()).thenAnswer((_) async => Ok(config()));
      when(() => auth.restoreSession()).thenAnswer(
        (_) async => const Ok(
          AppUser(
            id: 'u1',
            isPhoneVerified: true,
            isEmailVerified: false,
            hasPassword: false,
            hasAcceptedTerms: true,
            isProfileComplete: true,
            locale: 'ar',
          ),
        ),
      );
    },
    build: build,
    act: (vm) => vm.start(),
    expect: () => [const IntroReady(hasSession: true)],
  );

  blocTest<IntroViewModel, IntroState>(
    'forces an update below the minimum version, with the store link',
    setUp: () =>
        when(() => configRepository.load()).thenAnswer((_) async => Ok(config(minimum: '1.1.0'))),
    build: build,
    act: (vm) => vm.start(),
    expect: () => [
      const IntroForceUpdate(storeUrl: 'https://play.google.com/store/apps/details?id=app.fitwear'),
    ],
  );

  blocTest<IntroViewModel, IntroState>(
    'shows maintenance when the API says so',
    setUp: () =>
        when(() => configRepository.load()).thenAnswer((_) async => Ok(config(maintenance: true))),
    build: build,
    act: (vm) => vm.start(),
    expect: () => [const IntroMaintenance()],
  );

  blocTest<IntroViewModel, IntroState>(
    'fails with the failure when there is no config at all, and can retry',
    setUp: () {
      var calls = 0;
      when(() => configRepository.load())
          .thenAnswer((_) async => calls++ == 0 ? const Err(NetworkFailure()) : Ok(config()));
    },
    build: build,
    act: (vm) async {
      await vm.start();
      await vm.start();
    },
    expect: () => [
      const IntroFailed(NetworkFailure()),
      const IntroLoading(),
      const IntroReady(hasSession: false),
    ],
  );

  blocTest<IntroViewModel, IntroState>(
    'ignores a second start while one is running',
    setUp: () => when(() => configRepository.load()).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      return Ok(config());
    }),
    build: build,
    act: (vm) => Future.wait([vm.start(), vm.start()]),
    expect: () => [const IntroReady(hasSession: false)],
    verify: (_) => verify(() => configRepository.load()).called(1),
  );

  blocTest<IntroViewModel, IntroState>(
    'sends first-time users to onboarding',
    setUp: () {
      when(() => configRepository.load()).thenAnswer((_) async => Ok(config()));
      when(() => onboarding.isCompleted).thenReturn(false);
    },
    build: build,
    act: (vm) => vm.start(),
    expect: () => [const IntroReady(hasSession: false, needsOnboarding: true)],
  );
}
