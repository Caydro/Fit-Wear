import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/location/data/services/device_location_service.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/location/domain/repositories/location_repository.dart';
import 'package:fit_wear/features/location/ui/view_models/location_picker_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements LocationRepository;

class _MockDevice extends Mock implements DeviceLocationService;

void main() {
  late _MockRepository repository;
  late _MockDevice device;
  const start = GeoPoint(30, 31);

  setUpAll(() => registerFallbackValue(const GeoPoint(0, 0)));

  setUp(() {
    repository = _MockRepository();
    device = _MockDevice();
    when(() => repository.describe(any(), cancelToken: any(named: 'cancelToken'))).thenAnswer(
      (invocation) async => Ok(
        PickedLocation(point: invocation.positionalArguments.first as GeoPoint, area: 'Zamalek'),
      ),
    );
  });

  LocationPickerViewModel build() =>
      LocationPickerViewModel(repository, device, initialCenter: start);

  test('typing searches once, after a pause, with the last query', () async {
    when(
      () => repository.search(
        any(),
        near: any(named: 'near'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Ok([PlaceSuggestion(placeId: 'p1', title: 'City Stars')]));
    final vm = build()
      ..queryChanged('Ci')
      ..queryChanged('Cit')
      ..queryChanged('City');

    await Future<void>.delayed(const Duration(milliseconds: 600));

    verify(
      () => repository.search(
        'City',
        near: start,
        cancelToken: any(named: 'cancelToken'),
      ),
    ).called(1);
    expect(vm.state.suggestions.single.title, 'City Stars');
    await vm.close();
  });

  test('one-letter queries do not search', () async {
    final vm = build()..queryChanged('C');
    await Future<void>.delayed(const Duration(milliseconds: 600));
    verifyNever(
      () => repository.search(
        any(),
        near: any(named: 'near'),
        cancelToken: any(named: 'cancelToken'),
      ),
    );
    await vm.close();
  });

  test('moving the map describes the new point after it settles', () async {
    final vm = build()..cameraIdle(const GeoPoint(30.06, 31.22));
    expect(vm.state.isDescribing, isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 650));

    expect(vm.state.isDescribing, isFalse);
    expect(vm.state.result.area, 'Zamalek');
    expect(vm.state.result.point, const GeoPoint(30.06, 31.22));
    await vm.close();
  });

  test('picking a suggestion moves the camera there', () async {
    const place = PickedLocation(point: GeoPoint(30.07, 31.34), area: 'City Stars');
    when(() => repository.place('p1')).thenAnswer((_) async => const Ok(place));
    final vm = build();

    await vm.selectSuggestion(const PlaceSuggestion(placeId: 'p1', title: 'City Stars'));

    expect(vm.state.cameraTarget, place.point);
    expect(vm.state.cameraMoveId, 1);
    expect(vm.state.result, place);
    await vm.close();
  });

  test('a camera settling a hair off the chosen place keeps its name', () async {
    const place = PickedLocation(point: GeoPoint(30.07, 31.34), area: 'City Stars');
    final vm = build()
      ..selectIdea(place)
      ..cameraIdle(const GeoPoint(30.070000004, 31.339999996));

    expect(vm.state.result, place);
    expect(vm.state.isDescribing, isFalse);
    await vm.close();
  });

  test('ideas start the map in the middle, but never pull it from under the member', () async {
    const ideas = PlaceIdeas(
      center: GeoPoint(30.04, 31.25),
      places: [PickedLocation(point: GeoPoint(30.05, 31.26), area: 'City Stars')],
    );
    final fresh = build();
    await fresh.loadIdeas(() async => const Ok(ideas));
    expect(fresh.state.cameraTarget, ideas.center);
    expect(fresh.state.ideas, ideas.places);
    await fresh.close();

    final moved = build()..cameraIdle(const GeoPoint(30.2, 31.4));
    await moved.loadIdeas(() async => const Ok(ideas));
    expect(moved.state.cameraTarget, isNull);
    expect(moved.state.ideas, ideas.places);
    await moved.close();
  });

  test('refused location access is reported, not ignored', () async {
    when(() => device.requestAccess()).thenAnswer((_) async => LocationAccess.deniedForever);
    final vm = build();

    await vm.useMyLocation();

    expect(vm.state.locationAccess, LocationAccess.deniedForever);
    expect(vm.state.isLocating, isFalse);
    await vm.close();
  });

  test('closing cancels pending work', () async {
    final tokens = <CancelToken>[];
    when(() => repository.describe(any(), cancelToken: any(named: 'cancelToken')))
        .thenAnswer((invocation) async {
          tokens.add(invocation.namedArguments[#cancelToken] as CancelToken);
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return const Ok(PickedLocation(point: start));
        });
    final vm = build()..cameraIdle(const GeoPoint(30.1, 31.1));
    await Future<void>.delayed(const Duration(milliseconds: 550));
    await vm.close();

    expect(tokens.single.isCancelled, isTrue);
  });
}
