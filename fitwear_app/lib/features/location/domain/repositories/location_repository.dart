import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';

/// Finding places and naming points on the map.
abstract interface class LocationRepository {
  Future<Result<List<PlaceSuggestion>>> search(
    String query, {
    GeoPoint? near,
    CancelToken? cancelToken,
  });
  Future<Result<PickedLocation>> place(String placeId);
  Future<Result<PickedLocation>> describe(GeoPoint point, {CancelToken? cancelToken});
}
