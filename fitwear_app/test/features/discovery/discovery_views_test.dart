import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart';
import 'package:fit_wear/features/discovery/ui/view_models/favorite_hearts_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/item_feed_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/saved_searches_view_model.dart';
import 'package:fit_wear/features/discovery/ui/view_models/search_view_model.dart';
import 'package:fit_wear/features/discovery/ui/views/favorites_view.dart';
import 'package:fit_wear/features/discovery/ui/views/home_view.dart';
import 'package:fit_wear/features/discovery/ui/views/saved_searches_view.dart';
import 'package:fit_wear/features/discovery/ui/views/search_view.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';

class _MockDiscovery extends Mock implements DiscoveryRepository;

class _MockArea extends Mock implements SearchAreaRepository;

class _MockFavorites extends Mock implements FavoritesRepository;

class _MockAuth extends Mock implements AuthRepository;

class _Recent implements RecentSearchesStore {
  _Recent(this.items);

  final List<String> items;

  @override
  List<String> load() => List.of(items);

  @override
  Future<void> add(String query) async => items.insert(0, query);

  @override
  Future<void> remove(String query) async => items.remove(query);

  @override
  Future<void> clear() async => items.clear();
}

const _jacket = ItemCard(
  id: 'i1',
  status: ItemStatus.active,
  title: 'Denim jacket',
  dealType: DealType.sell,
  price: Money(45000, 'EGP'),
  area: 'Maadi',
  distanceKm: 2.5,
  isFavorite: false,
);

/// Lets mocked futures finish without waiting on endless shimmer animations.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(() {
    registerFallbackValue(const SearchFilters());
    registerFallbackValue(ItemSort.newest);
    registerFallbackValue(CancelToken());
  });

  late _MockDiscovery discovery;
  late _MockArea area;
  late FavoriteHeartsViewModel hearts;
  late StreamController<Set<String>> changes;

  setUp(() {
    discovery = _MockDiscovery();
    area = _MockArea();
    when(() => area.current(refresh: any(named: 'refresh'))).thenAnswer(
      (_) async => const SearchArea(source: SearchAreaSource.homeCity, cityName: 'Cairo'),
    );
    when(
      () => discovery.search(
        any(),
        any(),
        near: any(named: 'near'),
        cursor: any(named: 'cursor'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Ok(CursorPage(items: [_jacket])));
    final favorites = _MockFavorites();
    changes = StreamController<Set<String>>.broadcast();
    when(() => favorites.changes).thenAnswer((_) => changes.stream);
    when(() => favorites.isFavorite(any(), serverValue: any(named: 'serverValue')))
        .thenReturn(false);
    hearts = FavoriteHeartsViewModel(favorites, _MockAuth());
  });

  tearDown(() async {
    await hearts.close();
    await changes.close();
  });

  Widget withHearts(Widget child) => BlocProvider.value(value: hearts, child: child);

  testWidgets('home shows the area and cards with distance and a heart', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      withHearts(
        HomeView(
          createFeed: (_) => ItemFeedViewModel(discovery, area),
          onOpenItem: (_, _) {},
          onOpenMap: (_) {},
          onOpenFavorites: (_) {},
        ),
      ),
    );
    await _settle(tester);

    expect(find.text('Near Cairo'), findsOneWidget);
    expect(find.text('Denim jacket'), findsOneWidget);
    expect(find.textContaining('2.5 km away'), findsOneWidget);
    expect(find.bySemanticsLabel('Save'), findsOneWidget);
  });

  testWidgets('search starts with recent searches and runs one on tap', (tester) async {
    final recent = _Recent(['hoodie']);
    final viewModel = SearchViewModel(discovery, recent);
    await tester.pumpApp(
      withHearts(
        BlocProvider.value(
          value: viewModel,
          child: SearchView(
            createResults: (filters, sort) =>
                ItemFeedViewModel(discovery, area, filters: filters, sort: sort),
            createFilters: (_) => throw UnimplementedError(),
            onOpenItem: (_, _) {},
            onOpenMap: (_, _) {},
            isSignedIn: () => false,
            onNeedsSignIn: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Recent searches'), findsOneWidget);
    await tester.tap(find.text('hoodie'));
    await _settle(tester);

    expect(viewModel.state.phase, SearchPhase.results);
    expect(find.text('Denim jacket'), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
    await tester.runAsync(viewModel.close);
  });

  testWidgets('saved items: empty state', (tester) async {
    final favorites = _MockFavorites();
    final favChanges = StreamController<Set<String>>.broadcast();
    when(() => favorites.changes).thenAnswer((_) => favChanges.stream);
    when(() => discovery.favorites(any(), cancelToken: any(named: 'cancelToken')))
        .thenAnswer((_) async => const Ok(CursorPage<ItemCard>(items: [])));
    final viewModel = FavoritesViewModel(discovery, favorites);
    unawaited(viewModel.refresh());
    await tester.pumpApp(
      withHearts(
        BlocProvider.value(
          value: viewModel,
          child: FavoritesView(onOpenItem: (_, _) {}),
        ),
      ),
    );
    await _settle(tester);

    expect(find.text('No saved items yet'), findsOneWidget);
    await tester.runAsync(viewModel.close);
    await tester.runAsync(favChanges.close);
  });

  testWidgets('saved searches list shows the alert switch', (tester) async {
    when(() => discovery.savedSearches()).thenAnswer(
      (_) async => const Ok([
        SavedSearch(
          id: 's1',
          name: 'Denim M',
          filters: SearchFilters(query: 'denim'),
          alertEnabled: true,
        ),
      ]),
    );
    final viewModel = SavedSearchesViewModel(discovery);
    unawaited(viewModel.load());
    await tester.pumpApp(
      BlocProvider.value(
        value: viewModel,
        child: SavedSearchesView(onOpen: (_, _) {}),
      ),
    );
    await _settle(tester);

    expect(find.text('Denim M'), findsOneWidget);
    expect(find.text('"denim"'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tester.runAsync(viewModel.close);
  });
}
