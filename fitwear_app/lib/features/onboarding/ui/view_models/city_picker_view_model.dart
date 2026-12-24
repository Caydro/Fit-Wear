import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// The cities, narrowed down by what is typed.
class CityPickerState extends Equatable {
  const CityPickerState({
    this.status = LoadStatus.loading,
    this.cities = const [],
    this.query = '',
    this.failure,
    this.selected,
  });

  final LoadStatus status;
  final List<CityRef> cities;
  final String query;
  final Failure? failure;
  final CityRef? selected;

  List<CityRef> get visible {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return cities;
    return cities
        .where(
          (city) =>
              city.name.toLowerCase().contains(q) || city.governorate.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  List<Object?> get props => [status, cities, query, failure, selected];
}

/// S06: pick your city when location access is refused.
@injectable
class CityPickerViewModel extends Cubit<CityPickerState> {
  CityPickerViewModel(this._catalog, this._onboarding) : super(const CityPickerState());

  final CatalogRepository _catalog;
  final OnboardingRepository _onboarding;

  Future<void> load() async {
    emit(CityPickerState(query: state.query));
    final result = await _catalog.cities();
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(CityPickerState(status: LoadStatus.ready, cities: value, query: state.query));
      case Err(:final failure):
        emit(CityPickerState(status: LoadStatus.failure, failure: failure, query: state.query));
    }
  }

  void queryChanged(String query) => emit(
    CityPickerState(
      status: state.status,
      cities: state.cities,
      query: query,
      failure: state.failure,
    ),
  );

  Future<void> select(CityRef city) async {
    await _onboarding.setHomeCity(city);
    await _onboarding.complete();
    if (isClosed) return;
    emit(
      CityPickerState(
        status: state.status,
        cities: state.cities,
        query: state.query,
        selected: city,
      ),
    );
  }
}
