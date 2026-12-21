import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const full = SearchFilters(
    query: ' denim ',
    categoryId: 5,
    audiences: {'women'},
    sizeValueIds: {3, 4},
    mySizes: true,
    materialIds: {2},
    brandIds: {9},
    localBrandsOnly: true,
    conditions: {ItemCondition.likeNew},
    colorIds: {1},
    dealTypes: {DealType.exchangeOrSell},
    priceMinMinor: 1000,
    priceMaxMinor: 50000,
    radiusKm: 10,
    delivery: DeliveryFilter.shipping,
  );

  test('query parameters use API names, arrays and the point', () {
    final query = full.toQuery(near: const GeoPoint(30, 31));

    expect(query['q'], 'denim');
    expect(query['audience[]'], ['women']);
    expect(query['condition[]'], ['like_new']);
    expect(query['deal_type[]'], ['exchange_or_sell']);
    expect(query['my_sizes'], 1);
    expect(query['delivery'], 'shipping');
    expect(query['lat'], 30);
    expect(query['radius_km'], 10);
  });

  test('no point means no distance filter, and a city replaces the radius', () {
    expect(full.toQuery().containsKey('radius_km'), isFalse);
    final city = full.copyWith(clearDistance: true).copyWith(cityId: 2, radiusKm: 10);
    expect(city.toQuery(near: const GeoPoint(30, 31)).containsKey('radius_km'), isFalse);
  });

  test('saved-search JSON round-trips', () {
    final back = SearchFilters.fromSavedJson(full.toSavedJson());
    expect(back, full.copyWith(query: 'denim'));
  });

  test('active count ignores the query and distance; cleared keeps them', () {
    expect(full.activeCount, 10);
    final cleared = full.cleared();
    expect(cleared.activeCount, 0);
    expect(cleared.query, full.query);
    expect(cleared.radiusKm, 10);
  });
}
