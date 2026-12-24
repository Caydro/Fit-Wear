import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';

/// A point on the map.
class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// About 2 metres. The map reports back slightly rounded coordinates after a camera move.
  static const _sameSpotDegrees = 0.00002;

  bool isSameSpotAs(GeoPoint other) =>
      (latitude - other.latitude).abs() < _sameSpotDegrees &&
      (longitude - other.longitude).abs() < _sameSpotDegrees;

  @override
  List<Object?> get props => [latitude, longitude];
}

/// A place found while typing; its position is looked up when chosen.
class PlaceSuggestion extends Equatable {
  const PlaceSuggestion({required this.placeId, required this.title, this.subtitle});

  final String placeId;
  final String title;
  final String? subtitle;

  @override
  List<Object?> get props => [placeId, title, subtitle];
}

/// A point on the map with what the server knows about it.
class PickedLocation extends Equatable {
  const PickedLocation({required this.point, this.area, this.address, this.city});

  final GeoPoint point;
  final String? area;
  final String? address;
  final CityRef? city;

  /// Short human label: area, else city.
  String? get label => area ?? city?.name;

  @override
  List<Object?> get props => [point, area, address, city];
}

/// Where to start the map, and places worth picking around it.
class PlaceIdeas extends Equatable {
  const PlaceIdeas({this.center, this.places = const []});

  final GeoPoint? center;
  final List<PickedLocation> places;

  @override
  List<Object?> get props => [center, places];
}

/// What the member allowed, or whether location is off on the phone.
enum LocationAccess { granted, denied, deniedForever, serviceDisabled }
