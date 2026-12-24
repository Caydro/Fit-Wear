import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The saved searches and the change in progress.
class SavedSearchesState extends Equatable {
  const SavedSearchesState({
    this.status = LoadStatus.loading,
    this.searches = const [],
    this.failure,
    this.actionFailure,
    this.busyIds = const {},
  });

  final LoadStatus status;
  final List<SavedSearch> searches;
  final Failure? failure;

  /// A toggle or delete that failed; shown once as a snackbar.
  final Failure? actionFailure;
  final Set<String> busyIds;

  SavedSearchesState copyWith({
    LoadStatus? status,
    List<SavedSearch>? searches,
    Failure? failure,
    Failure? actionFailure,
    Set<String>? busyIds,
  }) => SavedSearchesState(
    status: status ?? this.status,
    searches: searches ?? this.searches,
    failure: failure,
    actionFailure: actionFailure,
    busyIds: busyIds ?? this.busyIds,
  );

  @override
  List<Object?> get props => [status, searches, failure, actionFailure, busyIds];
}

/// S14 saved searches with their alert switches.
class SavedSearchesViewModel extends Cubit<SavedSearchesState> {
  SavedSearchesViewModel(this._discovery) : super(const SavedSearchesState());

  final DiscoveryRepository _discovery;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final result = await _discovery.savedSearches();
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(status: LoadStatus.ready, searches: value),
      Err(:final failure) => state.copyWith(status: LoadStatus.failure, failure: failure),
    });
  }

  Future<void> setAlert(SavedSearch search, {required bool enabled}) async {
    if (state.busyIds.contains(search.id)) return;
    emit(
      state.copyWith(busyIds: {...state.busyIds, search.id}, searches: _replace(search, enabled)),
    );
    final result = await _discovery.setAlert(search.id, enabled: enabled);
    if (isClosed) return;
    final busy = {...state.busyIds}..remove(search.id);
    emit(switch (result) {
      Ok(:final value) => state.copyWith(busyIds: busy, searches: _swap(value)),
      Err(:final failure) => state.copyWith(
        busyIds: busy,
        searches: _replace(search, search.alertEnabled),
        actionFailure: failure,
      ),
    });
  }

  Future<void> delete(SavedSearch search) async {
    if (state.busyIds.contains(search.id)) return;
    final before = state.searches;
    emit(state.copyWith(searches: before.where((s) => s.id != search.id).toList()));
    final result = await _discovery.deleteSavedSearch(search.id);
    if (isClosed) return;
    if (result case Err(:final failure)) {
      emit(state.copyWith(searches: before, actionFailure: failure));
    }
  }

  List<SavedSearch> _replace(SavedSearch search, bool enabled) => _swap(
    SavedSearch(id: search.id, name: search.name, filters: search.filters, alertEnabled: enabled),
  );

  List<SavedSearch> _swap(SavedSearch updated) =>
      state.searches.map((s) => s.id == updated.id ? updated : s).toList();
}
