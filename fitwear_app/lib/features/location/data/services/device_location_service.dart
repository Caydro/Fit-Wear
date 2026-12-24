import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

/// The phone's own location. Wraps geolocator.
abstract interface class DeviceLocationService {
  Future<LocationAccess> checkAccess();
  Future<LocationAccess> requestAccess();
  Future<GeoPoint?> currentPosition();
  Future<bool> openSettings();
}

/// The phone's position, asked for only when needed.
@LazySingleton(as: DeviceLocationService)
class GeolocatorLocationService implements DeviceLocationService {
  static const _timeout = Duration(seconds: 10);

  @override
  Future<LocationAccess> checkAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocationAccess.serviceDisabled;
    return _map(await Geolocator.checkPermission());
  }

  @override
  Future<LocationAccess> requestAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocationAccess.serviceDisabled;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return _map(permission);
  }

  @override
  Future<GeoPoint?> currentPosition() async {
    if (await checkAccess() != LocationAccess.granted) return null;
    final position = await Geolocator.getCurrentPosition(
      // City-block accuracy is enough and is faster and kinder to the battery.
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: _timeout,
      ),
    );
    return GeoPoint(position.latitude, position.longitude);
  }

  @override
  Future<bool> openSettings() => Geolocator.openAppSettings();

  static LocationAccess _map(LocationPermission permission) => switch (permission) {
    LocationPermission.always || LocationPermission.whileInUse => LocationAccess.granted,
    LocationPermission.deniedForever => LocationAccess.deniedForever,
    _ => LocationAccess.denied,
  };
}
