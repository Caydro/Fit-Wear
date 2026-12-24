import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/resilience/debouncer.dart';
import 'package:fit_wear/features/location/data/services/device_location_service.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/location/domain/repositories/location_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The point under the pin and what is known about it.
class LocationPickerState extends Equatable {
  const LocationPickerState({
    required this.center,
    this.picked,
    this.isDescribing = false,
    this.query = '',
    this.suggestions = const [],
    this.isSearching = false,
    this.searchFailure,
    this.isLocating = false,
    this.locationAccess,
    this.cameraTarget,
    this.cameraMoveId = 0,
    this.ideas = const [],
  });

  /// Point under the centre pin.
  final GeoPoint center;
  final PickedLocation? picked;
  final bool isDescribing;
  final String query;
  final List<PlaceSuggestion> suggestions;
  final bool isSearching;
  final Failure? searchFailure;
  final bool isLocating;

  /// Set when the member asked for "my location" and access wasn't granted.
  final LocationAccess? locationAccess;

  /// A camera move the View should perform; [cameraMoveId] changes each time.
  final GeoPoint? cameraTarget;
  final int cameraMoveId;

  /// Places offered up front (public places between two members); empty for a plain picker.
  final List<PickedLocation> ideas;

  /// What gets saved: the described point, or at least the raw point.
  PickedLocation get result => picked ?? PickedLocation(point: center);

  LocationPickerState copyWith({
    GeoPoint? center,
    PickedLocation? picked,
    bool clearPicked = false,
    bool? isDescribing,
    String? query,
    List<PlaceSuggestion>? suggestions,
    bool? isSearching,
    Failure? searchFailure,
    bool? isLocating,
    LocationAccess? locationAccess,
    GeoPoint? cameraTarget,
    int? cameraMoveId,
    List<PickedLocation>? ideas,
  }) => LocationPickerState(
    center: center ?? this.center,
    picked: clearPicked ? null : (picked ?? this.picked),
    isDescribing: isDescribing ?? this.isDescribing,
    query: query ?? this.query,
    suggestions: suggestions ?? this.suggestions,
    isSearching: isSearching ?? this.isSearching,
    searchFailure: searchFailure,
    isLocating: isLocating ?? this.isLocating,
    locationAccess: locationAccess,
    cameraTarget: cameraTarget ?? this.cameraTarget,
    cameraMoveId: cameraMoveId ?? this.cameraMoveId,
    ideas: ideas ?? this.ideas,
  );

  @override
  List<Object?> get props => [
    center,
    picked,
    isDescribing,
    query,
    suggestions,
    isSearching,
    searchFailure,
    isLocating,
    locationAccess,
    cameraTarget,
    cameraMoveId,
    ideas,
  ];
}

/// S21: draggable map with a centre pin, "use my location", and place search.
/// Search is debounced and each new query cancels the previous request.
class LocationPickerViewModel extends Cubit<LocationPickerState> {
  LocationPickerViewModel(
    this._repository,
    this._device, {
    required GeoPoint initialCenter,
    PickedLocation? initial,
  }) : _initialCenter = initialCenter,
       super(LocationPickerState(center: initialCenter, picked: initial));

  final LocationRepository _repository;
  final DeviceLocationService _device;
  final GeoPoint _initialCenter;
  final _searchDebouncer = Debouncer(UiConfig.searchDebounce);
  final _describeDebouncer = Debouncer(UiConfig.mapIdleDebounce);
  CancelToken? _searchToken;
  CancelToken? _describeToken;

  static const _minQueryLength = 2;

  /// Fills in [LocationPickerState.ideas] and starts the map at their centre, unless the
  /// member already moved it. Without ideas the picker works as usual.
  Future<void> loadIdeas(Future<Result<PlaceIdeas>> Function() load) async {
    final result = await load();
    if (isClosed) return;
    if (result case Ok(:final value)) {
      emit(state.copyWith(ideas: value.places));
      final center = value.center;
      final untouched = state.center.isSameSpotAs(_initialCenter) && state.query.isEmpty;
      if (center != null && untouched) {
        _moveTo(center);
        cameraIdle(center);
      }
    }
  }

  void selectIdea(PickedLocation place) {
    _describeDebouncer.cancel();
    _describeToken?.cancel();
    _moveTo(place.point, picked: place);
  }

  /// Called when the map stops moving.
  void cameraIdle(GeoPoint center) {
    if (state.picked?.point.isSameSpotAs(center) ?? false) return;
    emit(state.copyWith(center: center, clearPicked: true, isDescribing: true));
    _describeDebouncer(() => _describe(center));
  }

  Future<void> _describe(GeoPoint point) async {
    _describeToken?.cancel();
    final token = _describeToken = CancelToken();
    final result = await _repository.describe(point, cancelToken: token);
    if (isClosed || token.isCancelled || point != state.center) return;
    emit(
      state.copyWith(
        isDescribing: false,
        picked: result.valueOrNull ?? PickedLocation(point: point),
      ),
    );
  }

  void queryChanged(String query) {
    emit(state.copyWith(query: query));
    _searchToken?.cancel();
    if (query.trim().length < _minQueryLength) {
      _searchDebouncer.cancel();
      emit(state.copyWith(suggestions: const [], isSearching: false));
      return;
    }
    emit(state.copyWith(isSearching: true));
    _searchDebouncer(() => _search(query.trim()));
  }

  Future<void> _search(String query) async {
    final token = _searchToken = CancelToken();
    final result = await _repository.search(query, near: state.center, cancelToken: token);
    if (isClosed || token.isCancelled) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(isSearching: false, suggestions: value));
      case Err(failure: CancelledFailure()):
        break;
      case Err(:final failure):
        emit(state.copyWith(isSearching: false, suggestions: const [], searchFailure: failure));
    }
  }

  Future<void> selectSuggestion(PlaceSuggestion suggestion) async {
    emit(state.copyWith(isSearching: true));
    final result = await _repository.place(suggestion.placeId);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        _moveTo(value.point, picked: value);
      case Err(:final failure):
        emit(state.copyWith(isSearching: false, searchFailure: failure));
    }
  }

  Future<void> useMyLocation() async {
    if (state.isLocating) return;
    emit(state.copyWith(isLocating: true));
    final access = await _device.requestAccess();
    if (isClosed) return;
    if (access != LocationAccess.granted) {
      emit(state.copyWith(isLocating: false, locationAccess: access));
      return;
    }
    final point = await _device.currentPosition();
    if (isClosed) return;
    if (point == null) {
      emit(state.copyWith(isLocating: false, locationAccess: LocationAccess.serviceDisabled));
      return;
    }
    emit(state.copyWith(isLocating: false));
    _moveTo(point);
    cameraIdle(point);
  }

  Future<void> openSettings() => _device.openSettings();

  void _moveTo(GeoPoint point, {PickedLocation? picked}) => emit(
    state.copyWith(
      center: point,
      picked: picked,
      clearPicked: picked == null,
      isDescribing: false,
      query: '',
      suggestions: const [],
      isSearching: false,
      cameraTarget: point,
      cameraMoveId: state.cameraMoveId + 1,
    ),
  );

  @override
  Future<void> close() {
    _searchDebouncer.dispose();
    _describeDebouncer.dispose();
    _searchToken?.cancel();
    _describeToken?.cancel();
    return super.close();
  }
}
