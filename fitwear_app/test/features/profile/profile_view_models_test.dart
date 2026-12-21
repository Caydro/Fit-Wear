import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:fit_wear/features/profile/ui/view_models/address_edit_view_model.dart';
import 'package:fit_wear/features/profile/ui/view_models/my_sizes_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockProfile extends Mock implements ProfileRepository;

class _MockCatalog extends Mock implements CatalogRepository;

const _letter = SizeSystem(
  id: 1,
  code: 'letter',
  name: 'Letter',
  values: [
    SizeValue(id: 10, value: 'M', label: 'M'),
    SizeValue(id: 11, value: 'L', label: 'L'),
  ],
);
const _kids = SizeSystem(
  id: 2,
  code: 'kids_age',
  name: 'Kids',
  values: [SizeValue(id: 20, value: '1-2y', label: '1-2 years')],
);

void main() {
  setUpAll(() {
    registerFallbackValue(const AddressDraft(label: 'x', latitude: 0, longitude: 0));
  });

  group('MySizesViewModel', () {
    late _MockProfile profile;
    late _MockCatalog catalog;

    setUp(() {
      profile = _MockProfile();
      catalog = _MockCatalog();
      when(() => catalog.sizeSystems()).thenAnswer((_) async => const Ok([_letter, _kids]));
      when(() => profile.sizes()).thenAnswer(
        (_) async => const Ok([
          UserSize(sizeValueId: 10, sizeSystem: 'letter', value: 'M', label: 'M', audience: 'men'),
        ]),
      );
    });

    test('loads saved sizes and opens on their audience', () async {
      final vm = MySizesViewModel(catalog, profile);
      await vm.load();

      expect(vm.state.status, LoadStatus.ready);
      expect(vm.state.audience, 'men');
      expect(vm.state.isSelected(10), isTrue);
      expect(vm.state.hasChanges, isFalse);
      await vm.close();
    });

    test('kids see age sizes, adults do not', () async {
      final vm = MySizesViewModel(catalog, profile);
      await vm.load();
      expect(vm.state.visibleSystems.map((s) => s.code), ['letter']);

      vm.audienceChanged('girls');
      expect(vm.state.visibleSystems.map((s) => s.code), ['kids_age']);
      await vm.close();
    });

    test('the same size can be saved for different audiences', () async {
      when(() => profile.replaceSizes(any())).thenAnswer((invocation) async {
        final sizes =
            invocation.positionalArguments.first as List<({int sizeValueId, String audience})>;
        return Ok([
          for (final s in sizes)
            UserSize(
              sizeValueId: s.sizeValueId,
              sizeSystem: 'letter',
              value: 'M',
              label: 'M',
              audience: s.audience,
            ),
        ]);
      });
      final vm = MySizesViewModel(catalog, profile);
      await vm.load();

      vm
        ..audienceChanged('women')
        ..toggle(10);
      expect(vm.state.hasChanges, isTrue);
      await vm.save();

      expect(vm.state.saveStatus, FormStatus.success);
      expect(vm.state.countFor('men'), 1);
      expect(vm.state.countFor('women'), 1);
      expect(vm.state.hasChanges, isFalse);
      await vm.close();
    });

    test('a load failure is shown with retry', () async {
      when(() => profile.sizes()).thenAnswer((_) async => const Err(NetworkFailure()));
      final vm = MySizesViewModel(catalog, profile);
      await vm.load();

      expect(vm.state.status, LoadStatus.failure);
      expect(vm.state.failure, isA<NetworkFailure>());
      await vm.close();
    });
  });

  group('AddressEditViewModel', () {
    late _MockProfile profile;
    const picked = PickedLocation(point: GeoPoint(30.05, 31.33), area: 'Nasr City');

    setUp(() => profile = _MockProfile());

    test('a place needs a point on the map', () async {
      final vm = AddressEditViewModel(profile, defaultLabel: 'Home');
      await vm.save();

      expect(vm.state.showErrors, isTrue);
      verifyNever(() => profile.createAddress(any(), idempotencyKey: any(named: 'idempotencyKey')));
      await vm.close();
    });

    test('saving twice after a failure reuses the idempotency key', () async {
      final keys = <String>[];
      when(() => profile.createAddress(any(), idempotencyKey: any(named: 'idempotencyKey')))
          .thenAnswer((invocation) async {
            keys.add(invocation.namedArguments[#idempotencyKey] as String);
            return const Err(TimeoutFailure());
          });
      final vm = AddressEditViewModel(profile, defaultLabel: 'Home')..locationPicked(picked);

      await vm.save();
      await vm.save();

      expect(keys.toSet(), hasLength(1));
      final draft =
          verify(
                () => profile.createAddress(
                  captureAny(),
                  idempotencyKey: any(named: 'idempotencyKey'),
                ),
              ).captured.last
              as AddressDraft;
      expect(draft.area, 'Nasr City');
      expect(draft.label, 'Home');
      await vm.close();
    });

    test('editing updates the existing place', () async {
      const existing = Address(
        id: 'a1',
        label: 'Work',
        latitude: 30,
        longitude: 31,
        isDefault: false,
      );
      when(() => profile.updateAddress(any(), any())).thenAnswer((_) async => const Ok(existing));
      final vm = AddressEditViewModel(profile, existing: existing)..defaultChanged(true);

      await vm.save();

      expect(vm.state.status, FormStatus.success);
      final draft =
          verify(() => profile.updateAddress('a1', captureAny())).captured.single as AddressDraft;
      expect(draft.isDefault, isTrue);
      await vm.close();
    });
  });
}
