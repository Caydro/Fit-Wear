import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// A size together with the audience it was chosen for.
typedef SizeChoice = ({int sizeValueId, String audience});

/// The sizes chosen, and whether they differ from what is saved.
class MySizesState extends Equatable {
  const MySizesState({
    this.status = LoadStatus.loading,
    this.systems = const [],
    this.selected = const {},
    this.saved = const {},
    this.audience = 'women',
    this.saveStatus = FormStatus.idle,
    this.failure,
  });

  final LoadStatus status;
  final List<SizeSystem> systems;
  final Set<SizeChoice> selected;
  final Set<SizeChoice> saved;

  /// Which audience the member is choosing sizes for right now.
  final String audience;
  final FormStatus saveStatus;
  final Failure? failure;

  static const maxSizes = 30;

  bool get hasChanges => !_sameSet(selected, saved);
  bool get isSaving => saveStatus == FormStatus.submitting;
  bool isSelected(int sizeValueId) =>
      selected.contains((sizeValueId: sizeValueId, audience: audience));
  int countFor(String audience) => selected.where((choice) => choice.audience == audience).length;

  static const _kidsAudiences = {'girls', 'boys', 'baby'};
  static const _kidsSystems = {'kids_age', 'shoe_eu'};

  /// Kids see age sizes and shoes; adults see every adult system.
  List<SizeSystem> get visibleSystems {
    final kids = _kidsAudiences.contains(audience);
    return systems
        .where((system) => kids ? _kidsSystems.contains(system.code) : system.code != 'kids_age')
        .toList();
  }

  static bool _sameSet(Set<SizeChoice> a, Set<SizeChoice> b) =>
      a.length == b.length && a.containsAll(b);

  MySizesState copyWith({
    LoadStatus? status,
    List<SizeSystem>? systems,
    Set<SizeChoice>? selected,
    Set<SizeChoice>? saved,
    String? audience,
    FormStatus? saveStatus,
    Failure? failure,
  }) => MySizesState(
    status: status ?? this.status,
    systems: systems ?? this.systems,
    selected: selected ?? this.selected,
    saved: saved ?? this.saved,
    audience: audience ?? this.audience,
    saveStatus: saveStatus ?? this.saveStatus,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, systems, selected, saved, audience, saveStatus, failure];
}

/// "My sizes": the feed and filters default to these.
@injectable
class MySizesViewModel extends Cubit<MySizesState> {
  MySizesViewModel(this._catalog, this._profile) : super(const MySizesState());

  final CatalogRepository _catalog;
  final ProfileRepository _profile;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final (systems, mine) = await (_catalog.sizeSystems(), _profile.sizes()).wait;
    if (isClosed) return;
    final failure = systems.failureOrNull ?? mine.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      return;
    }
    final saved = _toChoices(mine.valueOrNull!);
    emit(
      state.copyWith(
        status: LoadStatus.ready,
        systems: systems.valueOrNull,
        selected: saved,
        saved: saved,
        audience: saved.isEmpty ? state.audience : saved.first.audience,
      ),
    );
  }

  void audienceChanged(String audience) => emit(state.copyWith(audience: audience));

  void toggle(int sizeValueId) {
    final choice = (sizeValueId: sizeValueId, audience: state.audience);
    final next = {...state.selected};
    if (!next.remove(choice)) {
      if (next.length >= MySizesState.maxSizes) return;
      next.add(choice);
    }
    emit(state.copyWith(selected: next, saveStatus: FormStatus.idle));
  }

  Future<void> save() async {
    if (state.isSaving || !state.hasChanges) return;
    emit(state.copyWith(saveStatus: FormStatus.submitting));
    final result = await _profile.replaceSizes(state.selected.toList());
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        final saved = _toChoices(value);
        emit(state.copyWith(saveStatus: FormStatus.success, selected: saved, saved: saved));
      case Err(:final failure):
        emit(state.copyWith(saveStatus: FormStatus.failure, failure: failure));
    }
  }

  static Set<SizeChoice> _toChoices(List<UserSize> sizes) => {
    for (final size in sizes) (sizeValueId: size.sizeValueId, audience: size.audience),
  };
}
