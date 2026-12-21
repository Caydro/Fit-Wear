import 'dart:async';

import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/services/crash_reporter.dart';
import 'package:fit_wear/core/storage/key_value_store.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/discovery/data/repositories/discovery_repository_impl.dart';
import 'package:fit_wear/features/discovery/data/repositories/search_area_repository_impl.dart';
import 'package:fit_wear/features/discovery/data/services/discovery_api_service.dart';
import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/location/data/services/device_location_service.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements DiscoveryApiService;

class _MockAuth extends Mock implements AuthRepository;

class _MockDevice extends Mock implements DeviceLocationService;

class _MockOnboarding extends Mock implements OnboardingRepository;

class _MemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  String? getString(String key) => values[key];

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

ItemCard _card(String id, {bool? favorite}) =>
    ItemCard(id: id, status: ItemStatus.active, isFavorite: favorite);

void main() {
  group('FavoritesRepository', () {
    late _MockApi api;
    late StreamController<AppUser?> users;
    late FavoritesRepositoryImpl favorites;

    setUp(() {
      api = _MockApi();
      users = StreamController<AppUser?>.broadcast();
      final auth = _MockAuth();
      when(() => auth.userChanges).thenAnswer((_) => users.stream);
      favorites = FavoritesRepositoryImpl(api, ErrorMapper(const DebugLogCrashReporter()), auth);
    });

    tearDown(() async {
      await favorites.dispose();
      await users.close();
    });

    test('remembers what the server said', () {
      favorites.remember([_card('a', favorite: true), _card('b', favorite: false)]);
      expect(favorites.isFavorite('a'), isTrue);
      expect(favorites.isFavorite('b'), isFalse);
      expect(favorites.isFavorite('c', serverValue: true), isTrue);
    });

    test('a refused save springs back', () async {
      when(() => api.favorite('a')).thenThrow(Exception('boom'));
      final result = await favorites.toggle('a', currentlyFavorite: false);
      expect(result, isA<Err<bool>>());
      expect(favorites.isFavorite('a'), isFalse);
    });

    test('a double tap while saving is ignored', () async {
      final gate = Completer<Map<String, dynamic>>();
      when(() => api.favorite('a')).thenAnswer((_) => gate.future);
      final first = favorites.toggle('a', currentlyFavorite: false);
      final second = await favorites.toggle('a', currentlyFavorite: true);
      expect(second.valueOrNull, isTrue);
      gate.complete({'is_favorite': true});
      expect((await first).valueOrNull, isTrue);
      verify(() => api.favorite('a')).called(1);
    });

    test('signing out forgets the hearts', () async {
      favorites.remember([_card('a', favorite: true)]);
      users.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(favorites.isFavorite('a'), isFalse);
    });
  });

  group('RecentSearchesStore', () {
    test('newest first, no duplicates ignoring case, capped at ten', () async {
      final store = RecentSearchesStoreImpl(_MemoryStore());
      for (var i = 0; i < 12; i++) {
        await store.add('q$i');
      }
      await store.add('Q11');
      final recent = store.load();
      expect(recent.first, 'Q11');
      expect(recent.length, 10);
      expect(recent.where((q) => q.toLowerCase() == 'q11'), hasLength(1));
    });

    test('a corrupt value reads as empty', () {
      final memory = _MemoryStore()..values['search.recent'] = 'not json';
      expect(RecentSearchesStoreImpl(memory).load(), isEmpty);
    });
  });

  group('SearchAreaRepository', () {
    late _MockDevice device;
    late _MockOnboarding onboarding;
    var now = DateTime(2026);

    setUp(() {
      device = _MockDevice();
      onboarding = _MockOnboarding();
      now = DateTime(2026);
    });

    SearchAreaRepositoryImpl build() =>
        SearchAreaRepositoryImpl.withClock(device, onboarding, () => now);

    test('uses the phone when allowed and caches it', () async {
      when(() => device.checkAccess()).thenAnswer((_) async => LocationAccess.granted);
      when(() => device.currentPosition()).thenAnswer((_) async => const GeoPoint(30, 31));
      when(() => onboarding.homeCity).thenReturn(null);
      final repo = build();

      final area = await repo.current();
      await repo.current();
      expect(area.source, SearchAreaSource.device);
      verify(() => device.currentPosition()).called(1);

      now = now.add(const Duration(minutes: 6));
      await repo.current();
      verify(() => device.currentPosition()).called(1);
    });

    test('falls back to the home city, then to nowhere', () async {
      when(() => device.checkAccess()).thenAnswer((_) async => LocationAccess.denied);
      when(() => onboarding.homeCity).thenReturn(
        const CityRef(
          id: 1,
          slug: 'cairo',
          name: 'Cairo',
          governorate: 'Cairo',
          latitude: 30,
          longitude: 31,
        ),
      );
      expect((await build().current()).source, SearchAreaSource.homeCity);

      when(() => onboarding.homeCity).thenReturn(null);
      expect((await build().current()).point, isNull);
    });

    test('a GPS error is not fatal', () async {
      when(() => device.checkAccess()).thenAnswer((_) async => LocationAccess.granted);
      when(() => device.currentPosition()).thenThrow(Exception('timeout'));
      when(() => onboarding.homeCity).thenReturn(null);
      expect((await build().current()).source, SearchAreaSource.none);
    });
  });
}
