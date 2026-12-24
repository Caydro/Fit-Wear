import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart';
import 'package:fit_wear/features/location/data/services/device_location_service.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:injectable/injectable.dart';

/// Finds the best known area: the phone's position, else the home city.
@LazySingleton(as: SearchAreaRepository)
class SearchAreaRepositoryImpl implements SearchAreaRepository {
  SearchAreaRepositoryImpl(this._device, this._onboarding) : _clock = DateTime.now;

  /// Tests control time to check the cache expiry.
  SearchAreaRepositoryImpl.withClock(this._device, this._onboarding, this._clock);

  static const _maxAge = Duration(minutes: 5);

  final DeviceLocationService _device;
  final OnboardingRepository _onboarding;
  final DateTime Function() _clock;

  SearchArea? _cached;
  DateTime? _cachedAt;
  Future<SearchArea>? _inFlight;

  @override
  Future<SearchArea> current({bool refresh = false}) {
    final cachedAt = _cachedAt;
    if (!refresh &&
        _cached != null &&
        cachedAt != null &&
        _clock().difference(cachedAt) < _maxAge) {
      return Future.syncValue(_cached!);
    }
    // Several feeds ask at once on launch; share one lookup.
    return _inFlight ??= _resolve().whenComplete(() => _inFlight = null);
  }

  Future<SearchArea> _resolve() async {
    GeoPoint? point;
    try {
      if (await _device.checkAccess() == LocationAccess.granted) {
        point = await _device.currentPosition();
      }
    } on Object {
      // A slow or failing GPS fix falls back to the home city below.
      point = null;
    }
    final city = _onboarding.homeCity;
    final area = point != null
        ? SearchArea(point: point, source: SearchAreaSource.device, cityName: city?.name)
        : city != null
        ? SearchArea(
            point: GeoPoint(city.latitude, city.longitude),
            source: SearchAreaSource.homeCity,
            cityName: city.name,
          )
        : const SearchArea();
    _cached = area;
    _cachedAt = _clock();
    return area;
  }
}
