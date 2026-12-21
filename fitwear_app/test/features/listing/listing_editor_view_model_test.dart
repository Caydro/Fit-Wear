import 'dart:async';

import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fit_wear/features/listing/domain/models/listing_draft.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockListings extends Mock implements ListingRepository;

class _MockCatalog extends Mock implements CatalogRepository;

class _MemoryDrafts implements ListingDraftStore {
  ListingDraft? saved;

  @override
  Future<void> clear() async => saved = null;

  @override
  ListingDraft? load() => saved;

  @override
  Future<void> save(ListingDraft draft) async => saved = draft;
}

const _jacket = CategoryNode(
  id: 12,
  slug: 'denim-jackets',
  name: 'Denim jackets',
  audiences: ['men', 'women'],
  sizeSystems: ['letter'],
);
const _heels = CategoryNode(
  id: 13,
  slug: 'heels',
  name: 'Heels',
  audiences: ['women'],
  sizeSystems: ['shoe_eu'],
);
const _lookups = ListingLookups(
  categories: [
    CategoryNode(
      id: 1,
      slug: 'jackets',
      name: 'Jackets',
      audiences: ['men', 'women'],
      sizeSystems: [],
      children: [_jacket, _heels],
    ),
  ],
  materials: [],
  colors: [],
  tags: [],
  sizeSystems: [
    SizeSystem(
      id: 1,
      code: 'letter',
      name: 'Letter',
      values: [SizeValue(id: 100, value: 'M', label: 'M')],
    ),
    SizeSystem(
      id: 2,
      code: 'shoe_eu',
      name: 'Shoes',
      values: [SizeValue(id: 200, value: '40', label: 'EU 40')],
    ),
  ],
);

ItemDetails _details(String id, {ItemStatus status = ItemStatus.draft}) => ItemDetails(
  id: id,
  status: status,
  isOwner: true,
  photos: const [],
  seller: const SellerSummary(
    id: 's',
    isPhoneVerified: true,
    isIdVerified: false,
    ratingAvg: 0,
    ratingCount: 0,
    completedDeals: 0,
  ),
  negotiable: false,
  allowCashMeetup: true,
  deliveryMeetup: true,
  deliveryShipping: false,
);

const _photo = ItemPhoto(id: 9, thumbUrl: 't', mediumUrl: 'm', largeUrl: 'l');

ListingDraft _complete() => const ListingDraft(
  serverId: 'i1',
  photos: [DraftPhoto(key: 'p9', remote: _photo)],
  title: 'Blue denim jacket',
  audience: 'men',
  categoryId: 12,
  condition: ItemCondition.good,
  sizeValueId: 100,
  dealType: DealType.sell,
  priceMinor: 45000,
  latitude: 30,
  longitude: 31,
);

void main() {
  late _MockListings listings;
  late _MockCatalog catalog;
  late _MemoryDrafts drafts;

  setUpAll(() => registerFallbackValue(const ListingDraft()));

  setUp(() {
    listings = _MockListings();
    catalog = _MockCatalog();
    drafts = _MemoryDrafts();
    when(() => catalog.listingLookups()).thenAnswer((_) async => const Ok(_lookups));
    when(() => listings.save(any(), any())).thenAnswer((_) async => Ok(_details('i1')));
    when(() => listings.reorderPhotos(any(), any())).thenAnswer((_) async => const Ok([_photo]));
    when(() => listings.feePreview(any(), cancelToken: any(named: 'cancelToken'))).thenAnswer(
      (_) async => const Ok(
        FeePreview(
          priceMinor: 45000,
          commissionMinor: 4500,
          commissionVatMinor: 630,
          sellerReceivesMinor: 39870,
          currency: 'EGP',
        ),
      ),
    );
  });

  ListingEditorViewModel build() => ListingEditorViewModel(listings, catalog, drafts);

  test('a new listing picks up where the member left off', () async {
    drafts.saved = const ListingDraft(
      title: 'Half-done jacket',
      photos: [DraftPhoto(key: 'p9', remote: _photo)],
    );
    final vm = build();
    await vm.start();

    expect(vm.state.draft.title, 'Half-done jacket');
    expect(vm.state.step, EditorStep.details);
    await vm.close();
  });

  test('several photos create one server draft, then upload with progress', () async {
    final create = Completer<Result<ItemDetails>>();
    when(() => listings.createDraft(any(), idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) => create.future);
    var id = 0;
    when(
      () => listings.uploadPhoto(
        any(),
        any(),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((invocation) async {
      (invocation.namedArguments[#onProgress] as void Function(double))(0.5);
      return Ok(ItemPhoto(id: ++id, thumbUrl: 't', mediumUrl: 'm', largeUrl: 'l'));
    });
    final vm = build();
    await vm.start();

    final adding = vm.addPhotos(['/a.jpg', '/b.jpg']);
    await Future<void>.delayed(Duration.zero);
    expect(vm.state.isUploadingPhotos, isTrue);
    create.complete(Ok(_details('i1')));
    await adding;

    verify(() => listings.createDraft(any(), idempotencyKey: any(named: 'idempotencyKey')))
        .called(1);
    expect(vm.state.draft.serverId, 'i1');
    expect(vm.state.uploadedPhotoCount, 2);
    await vm.close();
  });

  test('a failed upload can be retried', () async {
    when(() => listings.createDraft(any(), idempotencyKey: any(named: 'idempotencyKey')))
        .thenAnswer((_) async => Ok(_details('i1')));
    var attempts = 0;
    when(
      () => listings.uploadPhoto(
        any(),
        any(),
        onProgress: any(named: 'onProgress'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => ++attempts == 1 ? const Err(NetworkFailure()) : const Ok(_photo));
    final vm = build();
    await vm.start();

    await vm.addPhotos(['/a.jpg']);
    expect(vm.state.hasFailedPhotos, isTrue);

    await vm.retryPhoto(vm.state.draft.photos.single.key);
    expect(vm.state.uploadedPhotoCount, 1);
    await vm.close();
  });

  test('"Next" is blocked until the step is complete', () async {
    final vm = build();
    await vm.start();
    vm.goTo(EditorStep.details);

    await vm.next();

    expect(vm.state.step, EditorStep.details);
    expect(vm.state.showStepErrors, isTrue);
    expect(
      vm.state.problemsFor(EditorStep.details).keys,
      containsAll(['title', 'audience', 'category_id', 'condition']),
    );
    verifyNever(() => listings.save(any(), any()));
    await vm.close();
  });

  test('changing to a type with other sizes clears the chosen size', () async {
    drafts.saved = const ListingDraft(
      serverId: 'i1',
      categoryId: 12,
      sizeValueId: 100,
      audience: 'women',
    );
    final vm = build();
    await vm.start();

    vm.typeSelected(_heels);

    expect(vm.state.draft.categoryId, 13);
    expect(vm.state.draft.sizeValueId, isNull);
    await vm.close();
  });

  test('typing a price asks the server what the seller will receive', () async {
    final vm = build();
    await vm.start();

    vm.update((d) => d.copyWith(dealType: DealType.sell, priceMinor: 45000));
    await Future<void>.delayed(const Duration(milliseconds: 600));

    expect(vm.state.feePreview?.sellerReceivesMinor, 39870);
    await vm.close();
  });

  test('publishing clears the saved draft', () async {
    drafts.saved = _complete();
    when(() => listings.publish('i1'))
        .thenAnswer((_) async => Ok(_details('i1', status: ItemStatus.active)));
    final vm = build();
    await vm.start();

    await vm.publish();

    expect(vm.state.published?.status, ItemStatus.active);
    expect(drafts.saved, isNull);
    await vm.close();
  });

  test('an unverified phone is reported as a blocker, not a crash', () async {
    drafts.saved = _complete();
    when(() => listings.publish('i1'))
        .thenAnswer((_) async => const Err(ForbiddenFailure(code: 'phone_unverified')));
    final vm = build();
    await vm.start();

    await vm.publish();

    expect(vm.state.blocker, PublishBlocker.phoneUnverified);
    expect(vm.state.published, isNull);
    await vm.close();
  });

  test('server field errors open the step that owns the field', () async {
    drafts.saved = _complete();
    when(() => listings.publish('i1')).thenAnswer(
      (_) async => const Err(
        ValidationFailure(
          fieldErrors: {
            'size_value_id': ['This size does not fit the chosen type.'],
          },
        ),
      ),
    );
    final vm = build();
    await vm.start();

    await vm.publish();

    expect(vm.state.step, EditorStep.size);
    expect(vm.state.fieldErrors['size_value_id'], 'This size does not fit the chosen type.');
    await vm.close();
  });

  test('editing a live listing saves without publishing again', () async {
    when(() => listings.item('i1'))
        .thenAnswer((_) async => Ok(_details('i1', status: ItemStatus.active)));
    final vm = build();
    await vm.start(itemId: 'i1');
    expect(vm.state.isEditingLiveItem, isTrue);

    vm.update((_) => _complete());
    await vm.publish();

    expect(vm.state.savedChanges, isTrue);
    verifyNever(() => listings.publish(any()));
    expect(drafts.saved, isNull, reason: 'live edits are not kept as a local draft');
    await vm.close();
  });
}
