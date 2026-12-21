import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';

class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}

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

enum LocationAccess { granted, denied, deniedForever, serviceDisabled }
