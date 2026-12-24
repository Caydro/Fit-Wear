import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/resilience/debouncer.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The filters being chosen and how many items they would find.
class FilterSheetState extends Equatable {
  const FilterSheetState({
    required this.draft,
    this.lookupsStatus = LoadStatus.loading,
    this.lookups,
    this.lookupsFailure,
    this.count,
    this.isCounting = false,
  });

  final SearchFilters draft;
  final LoadStatus lookupsStatus;
  final ListingLookups? lookups;
  final Failure? lookupsFailure;

  /// Matching items for the "Show N items" button; null while unknown.
  final int? count;
  final bool isCounting;

  /// Sizes offered: those of the chosen category, else every system.
  List<SizeSystem> get sizeSystems {
    final all = lookups?.sizeSystems ?? const <SizeSystem>[];
    final category = draft.categoryId;
    if (category == null || lookups == null) return all;
    final node = lookups!.typeById(category) ?? _parent(category);
    if (node == null || node.sizeSystems.isEmpty) return all;
    return all.where((system) => node.sizeSystems.contains(system.code)).toList();
  }

  CategoryNode? _parent(int id) {
    for (final parent in lookups?.categories ?? const <CategoryNode>[]) {
      if (parent.id == id) return parent;
    }
    return null;
  }

  FilterSheetState copyWith({
    SearchFilters? draft,
    LoadStatus? lookupsStatus,
    ListingLookups? lookups,
    Failure? lookupsFailure,
    int? count,
    bool clearCount = false,
    bool? isCounting,
  }) => FilterSheetState(
    draft: draft ?? this.draft,
    lookupsStatus: lookupsStatus ?? this.lookupsStatus,
    lookups: lookups ?? this.lookups,
    lookupsFailure: lookupsFailure ?? this.lookupsFailure,
    count: clearCount ? null : (count ?? this.count),
    isCounting: isCounting ?? this.isCounting,
  );

  @override
  List<Object?> get props => [draft, lookupsStatus, lookups, lookupsFailure, count, isCounting];
}

/// S12 filters: edits a draft and shows a live count; nothing applies until "Show results".
class FilterSheetViewModel extends Cubit<FilterSheetState> {
  FilterSheetViewModel(
    this._catalog,
    this._discovery,
    this._area,
    SearchFilters initial, {
    Duration debounce = const Duration(milliseconds: 350),
  }) : _debouncer = Debouncer(debounce),
       super(FilterSheetState(draft: initial));

  final CatalogRepository _catalog;
  final DiscoveryRepository _discovery;
  final SearchAreaRepository _area;
  final Debouncer _debouncer;
  CancelToken? _countToken;

  Future<void> load() async {
    emit(state.copyWith(lookupsStatus: LoadStatus.loading));
    final result = await _catalog.listingLookups();
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(lookupsStatus: LoadStatus.ready, lookups: value));
      case Err(:final failure):
        emit(state.copyWith(lookupsStatus: LoadStatus.failure, lookupsFailure: failure));
    }
    await _count();
  }

  void update(SearchFilters Function(SearchFilters draft) change) {
    final next = change(state.draft);
    if (next == state.draft) return;
    emit(state.copyWith(draft: next, isCounting: true));
    _debouncer(() => unawaited(_count()));
  }

  void reset() => update((draft) => draft.cleared().copyWith(clearDistance: true));

  Future<void> _count() async {
    _countToken?.cancel();
    final token = _countToken = CancelToken();
    final draft = state.draft;
    final area = await _area.current();
    final result = await _discovery.count(draft, near: area.point, cancelToken: token);
    if (isClosed || token.isCancelled || draft != state.draft) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(count: value, isCounting: false),
      // The button falls back to "Show results" without a number.
      Err() => state.copyWith(clearCount: true, isCounting: false),
    });
  }

  @override
  Future<void> close() async {
    _debouncer.dispose();
    _countToken?.cancel();
    await super.close();
  }
}
