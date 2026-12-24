import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/resilience/debouncer.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The items in view and the one tapped.
class MapSearchState extends Equatable {
  const MapSearchState({
    this.status = LoadStatus.loading,
    this.center,
    this.markers = const [],
    this.selected,
    this.failure,
    this.isRefreshing = false,
  });

  final LoadStatus status;

  /// Where the camera starts; null until the member's area is known.
  final GeoPoint? center;
  final List<MapMarkerItem> markers;
  final MapMarkerItem? selected;
  final Failure? failure;
  final bool isRefreshing;

  MapSearchState copyWith({
    LoadStatus? status,
    GeoPoint? center,
    List<MapMarkerItem>? markers,
    MapMarkerItem? selected,
    bool clearSelected = false,
    Failure? failure,
    bool? isRefreshing,
  }) => MapSearchState(
    status: status ?? this.status,
    center: center ?? this.center,
    markers: markers ?? this.markers,
    selected: clearSelected ? null : (selected ?? this.selected),
    failure: failure,
    isRefreshing: isRefreshing ?? this.isRefreshing,
  );

  @override
  List<Object?> get props => [status, center, markers, selected, failure, isRefreshing];
}

/// S13 map: items in the visible area, refreshed when the camera settles.
/// Markers sit on the public (fuzzed) points only.
class MapSearchViewModel extends Cubit<MapSearchState> {
  MapSearchViewModel(
    this._discovery,
    this._area, {
    this.filters = const SearchFilters(),
    this.fallbackCenter,
    Duration debounce = const Duration(milliseconds: 400),
  }) : _debouncer = Debouncer(debounce),
       super(const MapSearchState());

  final DiscoveryRepository _discovery;
  final SearchAreaRepository _area;
  final SearchFilters filters;
  final GeoPoint? fallbackCenter;
  final Debouncer _debouncer;
  CancelToken? _token;
  (GeoPoint, GeoPoint)? _lastBounds;

  Future<void> start() async {
    final area = await _area.current();
    if (isClosed) return;
    emit(state.copyWith(center: area.point ?? fallbackCenter, status: LoadStatus.ready));
  }

  /// Called when the map stops moving.
  void cameraIdle(GeoPoint southWest, GeoPoint northEast) {
    _lastBounds = (southWest, northEast);
    _debouncer(() => unawaited(_load(southWest, northEast)));
  }

  Future<void> retry() async {
    final bounds = _lastBounds;
    if (bounds != null) await _load(bounds.$1, bounds.$2);
  }

  Future<void> _load(GeoPoint southWest, GeoPoint northEast) async {
    _token?.cancel();
    final token = _token = CancelToken();
    emit(state.copyWith(isRefreshing: true));
    final result = await _discovery.map(filters, southWest, northEast, cancelToken: token);
    if (isClosed || token.isCancelled) return;
    switch (result) {
      case Ok(:final value):
        final selected = state.selected;
        emit(
          state.copyWith(
            markers: value,
            isRefreshing: false,
            clearSelected: selected != null && !value.contains(selected),
          ),
        );
      case Err(failure: CancelledFailure()):
        break;
      case Err(:final failure):
        emit(state.copyWith(isRefreshing: false, failure: failure));
    }
  }

  void select(MapMarkerItem? marker) =>
      emit(marker == null ? state.copyWith(clearSelected: true) : state.copyWith(selected: marker));

  @override
  Future<void> close() async {
    _debouncer.dispose();
    _token?.cancel();
    await super.close();
  }
}
