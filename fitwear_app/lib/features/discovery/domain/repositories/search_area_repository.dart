import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';

/// Where the search area came from.
enum SearchAreaSource { device, homeCity, none }

/// Where "near me" means: the phone's position when allowed, else the city the member picked.
class SearchArea extends Equatable {
  const SearchArea({this.point, this.source = SearchAreaSource.none, this.cityName});

  final GeoPoint? point;
  final SearchAreaSource source;
  final String? cityName;

  @override
  List<Object?> get props => [point, source, cityName];
}

/// Around where to search.
abstract interface class SearchAreaRepository {
  /// Cached for a few minutes; [refresh] asks the phone again.
  Future<SearchArea> current({bool refresh = false});
}
