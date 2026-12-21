import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:fit_wear/features/listing/ui/view_models/item_details_view_model.dart';
import 'package:fit_wear/features/listing/ui/views/item_details_view.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';

class _MockListings extends Mock implements ListingRepository;

const _seller = SellerSummary(
  id: 's1',
  name: 'Nour',
  isPhoneVerified: true,
  isIdVerified: false,
  ratingAvg: 4.8,
  ratingCount: 12,
  completedDeals: 9,
);

ItemDetails _item({
  required bool owner,
  DealType deal = DealType.exchangeOrSell,
  ItemStatus status = ItemStatus.active,
}) => ItemDetails(
  id: 'i1',
  status: status,
  isOwner: owner,
  title: 'Blue denim jacket',
  dealType: deal,
  price: const Money(45000, 'EGP'),
  sizeLabel: 'L',
  condition: ItemCondition.good,
  area: 'Nasr City',
  city: 'Cairo',
  photos: const [],
  seller: _seller,
  negotiable: false,
  allowCashMeetup: true,
  deliveryMeetup: true,
  deliveryShipping: false,
);

void main() {
  testWidgets('item card shows exchange badge, size and area', (tester) async {
    await tester.pumpApp(
      SizedBox(
        width: 180,
        child: ItemCardTile(
          item: const ItemCard(
            id: 'i1',
            status: ItemStatus.active,
            title: 'Hoodie',
            dealType: DealType.exchange,
            sizeLabel: 'M',
            area: 'Zamalek',
          ),
          onTap: () {},
        ),
      ),
    );

    expect(find.text('Exchange'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(find.text('Zamalek'), findsOneWidget);
  });

  Future<void> pumpDetails(
    WidgetTester tester,
    ItemDetails item, {
    void Function(DealIntent)? onIntent,
  }) async {
    // Tall phone so the details below the photo header are laid out.
    tester.view.physicalSize = const Size(400 * 2, 1600 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final repo = _MockListings();
    when(() => repo.item(any(), cancelToken: any(named: 'cancelToken')))
        .thenAnswer((_) async => Ok(item));
    final vm = ItemDetailsViewModel(repo, 'i1');
    await tester.pumpApp(
      BlocProvider.value(
        value: vm,
        child: ItemDetailsView(
          onOpenGallery: (_, _, _) {},
          onOpenSeller: (_, _) {},
          onEdit: (_, _) {},
          onShare: (_) {},
          onDealIntent: (_, _, intent) => onIntent?.call(intent),
          onDeleted: (_) {},
        ),
      ),
    );
    await tester.runAsync(vm.load);
    await tester.pump();
  }

  testWidgets('buyers of an exchange-or-sell item can propose an exchange or buy', (tester) async {
    DealIntent? tapped;
    await pumpDetails(tester, _item(owner: false), onIntent: (i) => tapped = i);

    expect(find.text('Blue denim jacket'), findsOneWidget);
    expect(find.text('Propose exchange'), findsOneWidget);
    await tester.tap(find.text('Buy'));
    expect(tapped, DealIntent.buy);
    expect(find.text('Nour'), findsOneWidget);
  });

  testWidgets('owners get edit and pause instead of deal buttons', (tester) async {
    await pumpDetails(tester, _item(owner: true));

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Buy'), findsNothing);
  });

  testWidgets('a draft tells its owner that only they can see it', (tester) async {
    await pumpDetails(tester, _item(owner: true, status: ItemStatus.draft));

    expect(find.textContaining('Only you can see it'), findsOneWidget);
    expect(find.text('Continue editing'), findsOneWidget);
  });
}
