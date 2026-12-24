import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/resilience/debouncer.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Nothing typed yet, typing with suggestions, or looking at results.
enum SearchPhase { idle, typing, results }

/// How saving the current search is going.
enum SaveSearchStatus { idle, saving, saved, failed }

/// The search page: text, suggestions, filters and order.
class SearchState extends Equatable {
  const SearchState({
    this.phase = SearchPhase.idle,
    this.text = '',
    this.recent = const [],
    this.suggestions = const [],
    this.filters = const SearchFilters(),
    this.sort = ItemSort.newest,
    this.saveStatus = SaveSearchStatus.idle,
    this.saveFailure,
  });

  final SearchPhase phase;

  /// What is in the search box right now (the applied query is in [filters]).
  final String text;
  final List<String> recent;
  final List<SearchSuggestion> suggestions;
  final SearchFilters filters;
  final ItemSort sort;
  final SaveSearchStatus saveStatus;
  final Failure? saveFailure;

  SearchState copyWith({
    SearchPhase? phase,
    String? text,
    List<String>? recent,
    List<SearchSuggestion>? suggestions,
    SearchFilters? filters,
    ItemSort? sort,
    SaveSearchStatus? saveStatus,
    Failure? saveFailure,
  }) => SearchState(
    phase: phase ?? this.phase,
    text: text ?? this.text,
    recent: recent ?? this.recent,
    suggestions: suggestions ?? this.suggestions,
    filters: filters ?? this.filters,
    sort: sort ?? this.sort,
    saveStatus: saveStatus ?? this.saveStatus,
    saveFailure: saveFailure,
  );

  @override
  List<Object?> get props => [
    phase,
    text,
    recent,
    suggestions,
    filters,
    sort,
    saveStatus,
    saveFailure,
  ];
}

/// S11 search: recent searches, suggestions while typing, then results with filters and sort.
/// The results list itself is an ItemFeedViewModel the View keeps in step with [SearchState].
class SearchViewModel extends Cubit<SearchState> {
  SearchViewModel(
    this._discovery,
    this._recent, {
    SearchFilters? initialFilters,
    ItemSort initialSort = ItemSort.newest,
    Duration debounce = const Duration(milliseconds: 300),
  }) : _debouncer = Debouncer(debounce),
       super(
         initialFilters == null
             ? SearchState(recent: _recent.load(), sort: initialSort)
             : SearchState(
                 phase: SearchPhase.results,
                 text: initialFilters.query,
                 recent: _recent.load(),
                 filters: initialFilters,
                 sort: initialSort,
               ),
       );

  static const _minSuggestionLength = 2;

  final DiscoveryRepository _discovery;
  final RecentSearchesStore _recent;
  final Debouncer _debouncer;
  CancelToken? _suggestToken;

  void textChanged(String text) {
    _debouncer.cancel();
    _suggestToken?.cancel();
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(text: text, phase: SearchPhase.idle, suggestions: const []));
      return;
    }
    emit(state.copyWith(text: text, phase: SearchPhase.typing));
    if (trimmed.length < _minSuggestionLength) {
      emit(state.copyWith(suggestions: const []));
      return;
    }
    _debouncer(() => unawaited(_suggest(trimmed)));
  }

  Future<void> _suggest(String query) async {
    final token = _suggestToken = CancelToken();
    final result = await _discovery.suggestions(query, cancelToken: token);
    if (isClosed || token.isCancelled || state.text.trim() != query) return;
    // Suggestions are a nicety: on failure keep typing without them.
    emit(state.copyWith(suggestions: result.valueOrNull ?? const []));
  }

  /// Runs the search for [query] (the box's text when null).
  Future<void> submit([String? query]) async {
    final q = (query ?? state.text).trim();
    _debouncer.cancel();
    _suggestToken?.cancel();
    if (q.isNotEmpty) await _recent.add(q);
    if (isClosed) return;
    emit(
      state.copyWith(
        text: q,
        phase: SearchPhase.results,
        suggestions: const [],
        recent: _recent.load(),
        filters: state.filters.copyWith(query: q),
        saveStatus: SaveSearchStatus.idle,
      ),
    );
  }

  /// A brand or type suggestion becomes a filter rather than free text.
  void pickSuggestion(SearchSuggestion suggestion) {
    _debouncer.cancel();
    _suggestToken?.cancel();
    final filters = switch (suggestion.type) {
      SuggestionType.category => state.filters.copyWith(
        query: '',
        categoryId: suggestion.id,
        categoryName: suggestion.label,
      ),
      SuggestionType.brand => state.filters.copyWith(query: '', brandIds: {suggestion.id}),
    };
    emit(
      state.copyWith(
        text: '',
        phase: SearchPhase.results,
        suggestions: const [],
        filters: filters,
        saveStatus: SaveSearchStatus.idle,
      ),
    );
  }

  /// Browse everything (empty query) straight from a category shortcut.
  void browse(SearchFilters filters) => emit(
    state.copyWith(
      text: filters.query,
      phase: SearchPhase.results,
      filters: filters,
      saveStatus: SaveSearchStatus.idle,
    ),
  );

  void applyFilters(SearchFilters filters) => emit(
    state.copyWith(
      filters: filters.copyWith(query: state.filters.query),
      saveStatus: SaveSearchStatus.idle,
    ),
  );

  void setSort(ItemSort sort) => emit(state.copyWith(sort: sort));

  void clearFilters() =>
      emit(state.copyWith(filters: state.filters.cleared(), saveStatus: SaveSearchStatus.idle));

  /// Back to recent searches.
  void clear() {
    _debouncer.cancel();
    _suggestToken?.cancel();
    emit(
      SearchState(
        recent: _recent.load(),
        sort: state.sort,
        filters: state.filters.cleared().copyWith(query: ''),
      ),
    );
  }

  Future<void> removeRecent(String query) async {
    await _recent.remove(query);
    if (!isClosed) emit(state.copyWith(recent: _recent.load()));
  }

  Future<void> clearRecent() async {
    await _recent.clear();
    if (!isClosed) emit(state.copyWith(recent: const []));
  }

  Future<void> saveSearch(String name) async {
    if (state.saveStatus == SaveSearchStatus.saving) return;
    emit(state.copyWith(saveStatus: SaveSearchStatus.saving));
    final result = await _discovery.saveSearch(name.trim(), state.filters);
    if (isClosed) return;
    switch (result) {
      case Ok():
        emit(state.copyWith(saveStatus: SaveSearchStatus.saved));
      case Err(:final failure):
        emit(state.copyWith(saveStatus: SaveSearchStatus.failed, saveFailure: failure));
    }
  }

  @override
  Future<void> close() async {
    _debouncer.dispose();
    _suggestToken?.cancel();
    await super.close();
  }
}
