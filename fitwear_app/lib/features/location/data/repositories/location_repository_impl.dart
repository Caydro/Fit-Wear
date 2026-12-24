import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/data/models/app_user_dto.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/location/data/services/places_api_service.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/location/domain/repositories/location_repository.dart';
import 'package:injectable/injectable.dart';

/// Places through our API, which asks Google.
@LazySingleton(as: LocationRepository)
class LocationRepositoryImpl with RepositoryGuard implements LocationRepository {
  LocationRepositoryImpl(this._api, this.errorMapper);

  final PlacesApiService _api;

  @override
  final ErrorMapper errorMapper;

  @override
  Future<Result<List<PlaceSuggestion>>> search(
    String query, {
    GeoPoint? near,
    CancelToken? cancelToken,
  }) => guard(
    () async => [
      for (final json in await _api.autocomplete(
        query,
        lat: near?.latitude,
        lng: near?.longitude,
        cancelToken: cancelToken,
      ))
        PlaceSuggestion(
          placeId: json['place_id'] as String,
          title: json['title'] as String,
          subtitle: json['subtitle'] as String?,
        ),
    ],
  );

  @override
  Future<Result<PickedLocation>> place(String placeId) => guard(() async {
    final json = await _api.details(placeId);
    return PickedLocation(
      point: GeoPoint((json['latitude'] as num).toDouble(), (json['longitude'] as num).toDouble()),
      area: json['title'] as String?,
      address: json['address'] as String?,
      city: _city(json['city']),
    );
  });

  @override
  Future<Result<PickedLocation>> describe(GeoPoint point, {CancelToken? cancelToken}) =>
      guard(() async {
        final json = await _api.reverseGeocode(
          point.latitude,
          point.longitude,
          cancelToken: cancelToken,
        );
        return PickedLocation(
          point: point,
          area: json['area'] as String?,
          address: json['address'] as String?,
          city: _city(json['city']),
        );
      });

  static CityRef? _city(Object? json) =>
      json == null ? null : CityDto.fromJson(json as Map<String, dynamic>).toDomain();
}
