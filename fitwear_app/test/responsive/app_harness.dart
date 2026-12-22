import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:fit_wear/app.dart';
import 'package:fit_wear/core/config/app_flavor.dart';
import 'package:fit_wear/core/di/injection.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/services/app_info_service.dart';
import 'package:fit_wear/core/services/connectivity_service.dart';
import 'package:fit_wear/core/services/crash_reporter.dart';
import 'package:fit_wear/core/services/current_locale.dart';
import 'package:fit_wear/core/storage/secure_store.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/session_view_model.dart';
import 'package:fit_wear/features/location/data/services/device_location_service.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/app_config_repository.dart';
import 'package:fit_wear/features/settings/domain/repositories/settings_repository.dart';
import 'package:fit_wear/features/settings/ui/view_models/app_preferences_view_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_http_adapter.dart';
import '../helpers/memory_secure_store.dart';

/// Window sizes that stand for the devices people use, in logical pixels.
enum Device {
  smallPhone(320, 568),
  phone(390, 844),
  phoneLandscape(844, 390),
  foldable(673, 841),
  tablet(800, 1280),
  tabletLandscape(1280, 800);

  Device(this.width, this.height);

  final double width;
  final double height;
}

/// Real API answers for a made-up member, recorded from the Laravel app.
class Fixtures {
  Fixtures._(this._json);

  factory Fixtures.load() => Fixtures._(
    jsonDecode(File('test/fixtures/api.json').readAsStringSync()) as Map<String, dynamic>,
  );

  final Map<String, dynamic> _json;

  String id(String name) => (_json['ids'] as Map<String, dynamic>)[name] as String;

  Future<FakeReply> answer(RequestOptions options) async {
    final answers = _json[options.headers['Accept-Language'] ?? 'en'] as Map<String, dynamic>;
    final path = options.uri.path.replaceFirst('/api/v1', '');
    if (options.method != 'GET') {
      final chat = RegExp(r'^/items/[^/]+/conversation$').hasMatch(path);
      return FakeReply(
        200,
        chat ? answers['/conversations/${id('chat')}'] as Object : envelope(null),
      );
    }
    final query = options.uri.queryParameters;
    final wanted = [
      if (path == '/deals') '/deals?role=${query['role']}&state=${query['state']}',
      path,
    ];
    for (final key in wanted) {
      if (answers[key] case final Object body) return FakeReply(200, body);
    }
    // Same endpoint recorded with a query string.
    for (final MapEntry(:key, :value) in answers.entries) {
      if (key.split('?').first == path) return FakeReply(200, value as Object);
    }
    return FakeReply(404, {'success': false, 'message': 'Not recorded: $path'});
  }
}

class _Online implements ConnectivityService {
  @override
  bool get hasNetwork => true;

  @override
  Stream<bool> get onNetworkChanged => const Stream.empty();

  @override
  Future<bool> checkNow() async => true;
}

class _QuietRealtime implements RealtimeClient {
  @override
  RealtimeState get state => RealtimeState.connected;

  @override
  Stream<RealtimeState> get states => const Stream.empty();

  @override
  Stream<RealtimeEvent> channel(String name) => const Stream.empty();
}

class _NoLocation implements DeviceLocationService {
  @override
  Future<LocationAccess> checkAccess() async => LocationAccess.denied;

  @override
  Future<LocationAccess> requestAccess() async => LocationAccess.denied;

  @override
  Future<GeoPoint?> currentPosition() async => null;

  @override
  Future<bool> openSettings() async => true;
}

/// No photos, so every image shows its placeholder.
class _NoPhotos extends Mock implements BaseCacheManager {
  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) => const Stream.empty();
}

class _AppInfo implements AppInfoService {
  @override
  Future<String> version() async => '1.0.0';

  @override
  String get platformKey => 'android';
}

/// The whole app on recorded answers: real router, view models and repositories.
class AppHarness {
  AppHarness._(this.tester, this.fixtures, this.router);

  final WidgetTester tester;
  final Fixtures fixtures;
  final GoRouter router;

  /// Every framework error (overflows above all), with the screen it happened on.
  final List<String> problems = [];
  String _screen = 'start';
  late final VoidCallback _restoreErrors;

  static Future<void> loadFonts() async {
    final manifest = json.decode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final family in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(family['family'] as String);
      for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  }

  /// With [link] the app is started by that address, as from a shared link, and does its own
  /// startup. Otherwise startup is done up front to save time.
  static Future<AppHarness> start(
    WidgetTester tester, {
    required Device device,
    String language = 'en',
    bool signedIn = true,
    double textScale = 1,
    String? link,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(device.width, device.height);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    if (link != null) tester.platformDispatcher.defaultRouteNameTestValue = link;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    // Native map views never finish creating here, so the map stays a blank area.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform_views,
      (call) => call.method == 'create' ? Completer<Object?>().future : Future.value(),
    );

    CachedNetworkImageProvider.defaultCacheManager = _NoPhotos();
    SharedPreferences.setMockInitialValues({
      'onboarding.completed': 'true',
      'settings.language': language,
      'safety.tips.seen': '1',
    });
    await getIt.reset();
    getIt.allowReassignment = true;
    await configureDependencies(
      environment: AppEnvironment.forFlavor(AppFlavor.dev),
      crashReporter: const DebugLogCrashReporter(),
    );
    final fixtures = Fixtures.load();
    final secure = MemorySecureStore();
    if (signedIn) {
      secure.values.addAll({
        'auth.access_token': 'test',
        'auth.refresh_token': 'test',
        'auth.access_expires_at': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      });
    }
    getIt
      ..registerSingleton<ConnectivityService>(_Online())
      ..registerSingleton<RealtimeClient>(_QuietRealtime())
      ..registerSingleton<DeviceLocationService>(_NoLocation())
      ..registerSingleton<AppInfoService>(_AppInfo())
      ..registerSingleton<SecureStore>(secure);
    getIt<Dio>().httpClientAdapter = FakeHttpAdapter(fixtures.answer);

    final auth = getIt<AuthRepository>();
    final harness = AppHarness._(tester, fixtures, createAppRouter(auth));
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      final message = details.exceptionAsString().split('\n').first;
      final widget = RegExp(r'file:///.*/lib/(\S+\.dart:\d+)').firstMatch('$details')?.group(1);
      harness.problems.add('${harness._screen}: $message${widget == null ? '' : ' [$widget]'}');
    };
    harness._restoreErrors = () => FlutterError.onError = previous;

    await tester.pumpWidget(
      FitWearApp(
        router: harness.router,
        preferences: AppPreferencesViewModel(
          getIt<SettingsRepository>(),
          getIt<CurrentLocale>(),
          deviceLanguageCode: language,
        ),
        session: SessionViewModel(auth),
      ),
    );
    if (link == null) {
      await harness.wait(getIt<AppConfigRepository>().load());
      await harness.wait(auth.restoreSession());
    } else {
      await harness.settle(40);
    }
    await harness.settle();
    return harness;
  }

  /// Requests only finish while frames run, so this pumps until [future] is done.
  Future<T> wait<T>(Future<T> future) async {
    var isDone = false;
    unawaited(future.whenComplete(() => isDone = true));
    for (var i = 0; i < 100 && !isDone; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    if (!isDone) fail('Still waiting after 5 seconds on $_screen');
    return await future;
  }

  /// Loaders spin forever, so this gives a screen time to load instead of waiting for quiet.
  Future<void> settle([int frames = 12]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(String name, String location, {Object? extra}) async {
    _screen = name;
    router.go(location, extra: extra);
    await settle();
  }

  /// Taps [target] on the open screen; [name] is what the result is reported as.
  Future<void> tap(String name, Finder target) async {
    _screen = name;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await settle();
  }

  /// Leaves nothing running behind the test.
  Future<void> stop() async {
    _screen = 'closing';
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    _restoreErrors();
  }
}
