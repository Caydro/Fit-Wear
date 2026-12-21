import 'package:fit_wear/features/listing/domain/models/listing_draft.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('API body uses snake_case enums and sends blanks as null', () {
    const draft = ListingDraft(
      title: '  Denim jacket ',
      description: '   ',
      condition: ItemCondition.newWithTags,
      dealType: DealType.exchangeOrSell,
      priceMinor: 45000,
      shippingPaidBy: ShippingPayer.buyer,
      brandOther: 'Local Co',
      brandId: 7,
    );
    final body = draft.toApi();

    expect(body['title'], 'Denim jacket');
    expect(body['description'], isNull);
    expect(body['condition'], 'new_with_tags');
    expect(body['deal_type'], 'exchange_or_sell');
    expect(body['shipping_paid_by'], 'buyer');
    expect(body['brand_other'], isNull, reason: 'a listed brand wins over free text');
  });

  test('saving on the device round-trips, dropping photos that never uploaded', () {
    const draft = ListingDraft(
      serverId: 'item1',
      title: 'Jacket',
      measurements: {'chest': 540},
      photos: [
        DraftPhoto(
          key: 'a',
          remote: ItemPhoto(id: 1, thumbUrl: 't', mediumUrl: 'm', largeUrl: 'l'),
        ),
        DraftPhoto(key: 'b', localPath: '/tmp/x.jpg', state: PhotoUploadState.uploading),
      ],
      latitude: 30.05,
      longitude: 31.33,
      area: 'Nasr City',
    );
    final restored = ListingDraft.fromJson(draft.toJson());

    expect(restored.serverId, 'item1');
    expect(restored.title, 'Jacket');
    expect(restored.measurements, {'chest': 540});
    expect(restored.photos.map((p) => p.key), ['a']);
    expect(restored.area, 'Nasr City');
  });

  test('enum mapping is two-way', () {
    for (final value in ItemStatus.values) {
      expect(enumFromApi(ItemStatus.values, enumToApi(value)), value);
    }
    expect(enumToApi(ItemStatus.pendingReview), 'pending_review');
  });
}
