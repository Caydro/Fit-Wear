import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart';
import 'package:fit_wear/features/discovery/ui/view_models/favorite_hearts_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/filter_sheet_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/item_feed_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/saved_searches_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/search_view_model.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';

class _MockDiscovery extends Mock implements DiscoveryRepository;

class _MockArea extends Mock implements SearchAreaRepository;

class _MockCatalog extends Mock implements CatalogRepository;

class _MockFavorites extends Mock implements FavoritesRepository;

class _MockAuth extends Mock implements AuthRepository;

class _MemoryRecent implements RecentSearchesStore {
  final List<String> items = [];

  @override
  List<String> load() => List.of(items);

  @override
  Future<void> add(String query) async => items
    ..remove(query)
    ..insert(0, query);

  @override
  Future<void> remove(String query) async => items.remove(query);

  @override
  Future<void> clear() async => items.clear();
}

const _here = GeoPoint(30, 31);
const _card = ItemCard(id: 'i1', status: ItemStatus.active);
const _saved = SavedSearch(
  id: 's1',
  name: 'Denim',
  filters: SearchFilters(query: 'denim'),
  alertEnabled: true,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const SearchFilters());
    registerFallbackValue(ItemSort.newest);
    registerFallbackValue(CancelToken());
    registerFallbackValue(_here);
  });

  late _MockDiscovery discovery;
  late _MockArea area;

  setUp(() {
    discovery = _MockDiscovery();
    area = _MockArea();
    when(() => area.current(refresh: any(named: 'refresh')))
        .thenAnswer((_) async => const SearchArea(point: _here, source: SearchAreaSource.device));
  });

  group('ItemFeedViewModel', () {
    test('searches near the member and reloads only when filters change', () async {
      when(
        () => discovery.search(
          any(),
          any(),
          near: any(named: 'near'),
          cursor: any(named: 'cursor'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => const Ok(CursorPage(items: [_card])));
      final feed = ItemFeedViewModel(discovery, area, sort: ItemSort.nearest);

      await feed.refresh();
      expect(feed.state.items, [_card]);
      expect(feed.area.source, SearchAreaSource.device);
      verify(
        () => discovery.search(
          const SearchFilters(),
          ItemSort.nearest,
          near: _here,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);

      await feed.update(sort: ItemSort.nearest);
      verifyNever(
        () => discovery.search(
          any(),
          any(),
          near: any(named: 'near'),
          cursor: any(named: 'cursor'),
          cancelToken: any(named: 'cancelToken'),
        ),
      );
      await feed.update(filters: const SearchFilters(query: 'x'));
      verify(
        () => discovery.search(
          const SearchFilters(query: 'x'),
          ItemSort.nearest,
          near: _here,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
      await feed.close();
    });
  });

  group('SearchViewModel', () {
    late _MemoryRecent recent;

    setUp(() => recent = _MemoryRecent());

    blocTest<SearchViewModel, SearchState>(
      'typing asks for suggestions once after a pause',
      setUp: () => when(() => discovery.suggestions('jea', cancelToken: any(named: 'cancelToken')))
          .thenAnswer(
            (_) async =>
                const Ok([SearchSuggestion(type: SuggestionType.category, id: 7, label: 'Jeans')]),
          ),
      build: () => SearchViewModel(discovery, recent, debounce: const Duration(milliseconds: 10)),
      act: (vm) async {
        vm
          ..textChanged('j')
          ..textChanged('je')
          ..textChanged('jea');
        await Future<void>.delayed(const Duration(milliseconds: 40));
      },
      verify: (vm) {
        expect(vm.state.phase, SearchPhase.typing);
        expect(vm.state.suggestions.single.label, 'Jeans');
        verify(() => discovery.suggestions(any(), cancelToken: any(named: 'cancelToken')))
            .called(1);
      },
    );

    blocTest<SearchViewModel, SearchState>(
      'submitting shows results and remembers the search',
      build: () => SearchViewModel(discovery, recent),
      act: (vm) => vm.submit(' denim '),
      verify: (vm) {
        expect(vm.state.phase, SearchPhase.results);
        expect(vm.state.filters.query, 'denim');
        expect(vm.state.recent, ['denim']);
      },
    );

    blocTest<SearchViewModel, SearchState>(
      'a type suggestion becomes a filter, not text',
      build: () => SearchViewModel(discovery, recent),
      act: (vm) => vm.pickSuggestion(
        const SearchSuggestion(type: SuggestionType.category, id: 7, label: 'Jeans'),
      ),
      verify: (vm) {
        expect(vm.state.filters.categoryId, 7);
        expect(vm.state.filters.query, isEmpty);
        expect(vm.state.phase, SearchPhase.results);
      },
    );

    blocTest<SearchViewModel, SearchState>(
      'applying filters keeps the typed query',
      build: () =>
          SearchViewModel(discovery, recent, initialFilters: const SearchFilters(query: 'hoodie')),
      act: (vm) => vm.applyFilters(const SearchFilters(conditions: {ItemCondition.good})),
      verify: (vm) {
        expect(vm.state.filters.query, 'hoodie');
        expect(vm.state.filters.conditions, {ItemCondition.good});
      },
    );

    blocTest<SearchViewModel, SearchState>(
      'saving reports success and ignores a second tap meanwhile',
      setUp: () =>
          when(() => discovery.saveSearch(any(), any())).thenAnswer((_) async => const Ok(_saved)),
      build: () =>
          SearchViewModel(discovery, recent, initialFilters: const SearchFilters(query: 'denim')),
      act: (vm) => Future.wait([vm.saveSearch('Denim'), vm.saveSearch('Denim')]),
      verify: (vm) {
        expect(vm.state.saveStatus, SaveSearchStatus.saved);
        verify(() => discovery.saveSearch('Denim', any())).called(1);
      },
    );
  });

  group('FilterSheetViewModel', () {
    late _MockCatalog catalog;

    setUp(() {
      catalog = _MockCatalog();
      when(() => catalog.listingLookups()).thenAnswer(
        (_) async => const Ok(
          ListingLookups(categories: [], materials: [], colors: [], tags: [], sizeSystems: []),
        ),
      );
    });

    test('loads lookups and keeps only the latest count', () async {
      final slow = Completer<Result<int>>();
      var calls = 0;
      when(
        () => discovery.count(
          any(),
          near: any(named: 'near'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) {
        calls++;
        return calls == 2 ? slow.future : Future.syncValue(Ok(calls * 10));
      });
      final vm = FilterSheetViewModel(
        catalog,
        discovery,
        area,
        const SearchFilters(),
        debounce: const Duration(milliseconds: 5),
      );

      await vm.load();
      expect(vm.state.lookupsStatus, LoadStatus.ready);
      expect(vm.state.count, 10);

      vm.update((d) => d.copyWith(dealTypes: {DealType.giveAway}));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      vm.update((d) => d.copyWith(dealTypes: {DealType.sell}));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      slow.complete(const Ok(999));
      await Future<void>.delayed(Duration.zero);

      expect(vm.state.count, 30);
      expect(vm.state.isCounting, isFalse);
      await vm.close();
    });
  });

  group('SavedSearchesViewModel', () {
    blocTest<SavedSearchesViewModel, SavedSearchesState>(
      'a failed alert switch flips back and says why',
      setUp: () {
        when(() => discovery.savedSearches()).thenAnswer((_) async => const Ok([_saved]));
        when(() => discovery.setAlert('s1', enabled: false))
            .thenAnswer((_) async => const Err(NetworkFailure()));
      },
      build: () => SavedSearchesViewModel(discovery),
      act: (vm) async {
        await vm.load();
        await vm.setAlert(_saved, enabled: false);
      },
      verify: (vm) {
        expect(vm.state.searches.single.alertEnabled, isTrue);
        expect(vm.state.actionFailure, isA<NetworkFailure>());
      },
    );

    blocTest<SavedSearchesViewModel, SavedSearchesState>(
      'a failed delete puts the search back',
      setUp: () {
        when(() => discovery.savedSearches()).thenAnswer((_) async => const Ok([_saved]));
        when(() => discovery.deleteSavedSearch('s1'))
            .thenAnswer((_) async => const Err(NetworkFailure()));
      },
      build: () => SavedSearchesViewModel(discovery),
      act: (vm) async {
        await vm.load();
        await vm.delete(_saved);
      },
      verify: (vm) => expect(vm.state.searches, [_saved]),
    );
  });

  group('FavoriteHeartsViewModel', () {
    test('guests are sent to sign in; members toggle', () async {
      final favorites = _MockFavorites();
      final auth = _MockAuth();
      final changes = StreamController<Set<String>>.broadcast();
      when(() => favorites.changes).thenAnswer((_) => changes.stream);
      when(() => favorites.isFavorite(any(), serverValue: any(named: 'serverValue')))
          .thenReturn(false);
      when(() => favorites.toggle('i1', currentlyFavorite: false))
          .thenAnswer((_) async => const Ok(true));
      final vm = FavoriteHeartsViewModel(favorites, auth);

      when(() => auth.currentUser).thenReturn(null);
      expect(await vm.toggle('i1'), isA<FavoriteNeedsSignIn>());

      when(() => auth.currentUser).thenReturn(testUser());
      final outcome = await vm.toggle('i1');
      expect(outcome, isA<FavoriteToggled>().having((o) => o.isFavorite, 'isFavorite', isTrue));

      changes.add({'i1'});
      await Future<void>.delayed(Duration.zero);
      expect(vm.state.version, 1);
      await vm.close();
      await changes.close();
    });
  });

  group('FavoritesViewModel', () {
    test('an item un-hearted elsewhere leaves the list', () async {
      final favorites = _MockFavorites();
      final changes = StreamController<Set<String>>.broadcast();
      when(() => favorites.changes).thenAnswer((_) => changes.stream);
      when(() => discovery.favorites(any(), cancelToken: any(named: 'cancelToken')))
          .thenAnswer((_) async => const Ok(CursorPage(items: [_card])));
      final vm = FavoritesViewModel(discovery, favorites);
      await vm.refresh();
      expect(vm.state.items, [_card]);

      when(() => favorites.isFavorite('i1', serverValue: true)).thenReturn(false);
      changes.add(const {});
      await Future<void>.delayed(Duration.zero);
      expect(vm.state.items, isEmpty);
      await vm.close();
      await changes.close();
    });
  });
}
