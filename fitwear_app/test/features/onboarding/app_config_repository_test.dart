import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/services/crash_reporter.dart';
import 'package:fit_wear/core/storage/key_value_store.dart';
import 'package:fit_wear/features/onboarding/data/repositories/app_config_repository_impl.dart';
import 'package:fit_wear/features/onboarding/data/services/config_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockService extends Mock implements ConfigApiService;

class _MemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  String? getString(String key) => values[key];

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  Future<void> setString(String key, String value) async => values[key] = value;
}

Map<String, dynamic> configJson({bool emptyFlags = false}) => {
  'currency': {'code': 'EGP', 'minor_unit': 2},
  'supported_locales': ['ar', 'en'],
  'app_version': {
    'minimum': {'android': '1.0.0', 'ios': '1.0.0'},
    'latest': {'android': '1.0.0', 'ios': '1.0.0'},
  },
  'store_urls': {
    'android': 'https://play.google.com/store/apps/details?id=app.fitwear',
    'ios': null,
  },
  'maintenance': false,
  // Laravel sends [] for an empty map; the DTO must accept it.
  'feature_flags': emptyFlags ? <Object>[] : {'give_away': true},
  'fees': {'commission_rate_bps': 1000},
  'limits': {
    'listing': {'max_photos': 10, 'title_min': 5, 'title_max': 80, 'description_max': 1000},
    'page_size': 20,
  },
  'search': {
    'distance_options_km': [1, 5, 10, 25, 50],
  },
};

void main() {
  late _MockService service;
  late _MemoryStore store;
  late DateTime now;

  setUp(() {
    service = _MockService();
    store = _MemoryStore();
    now = DateTime(2026, 12, 21);
  });

  AppConfigRepositoryImpl repository() => AppConfigRepositoryImpl(
    service,
    store,
    ErrorMapper(const DebugLogCrashReporter()),
    clock: () => now,
  );

  DioException offline() =>
      DioException.connectionError(requestOptions: RequestOptions(), reason: 'offline');

  test('parses fresh config, including empty maps sent as lists', () async {
    when(() => service.fetchConfig()).thenAnswer((_) async => configJson(emptyFlags: true));

    final result = await repository().load();

    expect(result.valueOrNull!.featureFlags, isEmpty);
    expect(result.valueOrNull!.distanceOptionsKm, [1, 5, 10, 25, 50]);
  });

  test('falls back to a recent cached copy when offline', () async {
    when(() => service.fetchConfig()).thenAnswer((_) async => configJson());
    await repository().load();

    when(() => service.fetchConfig()).thenThrow(offline());
    now = now.add(const Duration(days: 2));
    final result = await repository().load();

    expect(result.isOk, isTrue);
    expect(result.valueOrNull!.isEnabled('give_away'), isTrue);
  });

  test('ignores a cache older than the limit', () async {
    when(() => service.fetchConfig()).thenAnswer((_) async => configJson());
    await repository().load();

    when(() => service.fetchConfig()).thenThrow(offline());
    now = now.add(const Duration(days: 8));

    expect((await repository().load()).failureOrNull, isA<NetworkFailure>());
  });

  test('a corrupt cache is ignored, not fatal', () async {
    store.values['config.cache'] = '{not json';
    when(() => service.fetchConfig()).thenThrow(offline());

    final result = await repository().load();
    expect(result, isA<Err<Object?>>());
  });
}
