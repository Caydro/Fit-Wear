import 'dart:async';

import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/features/deals/data/services/deal_mappers.dart';
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_details_view_model.dart';
import 'package:fit_wear/features/deals/ui/views/deal_details_view.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../features/deals/deals_test.dart' show dealJson;
import '../helpers/pump_app.dart';

class _MockDeals extends Mock implements DealsRepository;

class _QuietRealtime implements RealtimeClient {
  @override
  RealtimeState get state => RealtimeState.connected;

  @override
  Stream<RealtimeState> get states => const Stream.empty();

  @override
  Stream<RealtimeEvent> channel(String name) => const Stream.empty();
}

const _card = ItemCard(
  id: 'i1',
  status: ItemStatus.active,
  title: 'A very long title for a vintage denim jacket with patches',
  dealType: DealType.exchangeOrSell,
  price: Money(125000, 'EGP'),
  sizeLabel: 'XL',
  area: 'Heliopolis, Cairo',
  distanceKm: 12.5,
);

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets('item cards fit a grid cell at double text size ($language)', (tester) async {
      await tester.pumpApp(
        const Center(
          child: SizedBox(
            width: 170,
            height: 290,
            child: ItemCardTile(item: _card, onTap: _noop),
          ),
        ),
        languageCode: language,
        textScale: 2,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('deal details read at large text in $language without overflow', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      addTearDown(tester.view.reset);
      final deals = _MockDeals();
      when(() => deals.get('d1')).thenAnswer((_) async => Ok(DealMappers.deal(dealJson())));
      final viewModel = DealDetailsViewModel(deals, _QuietRealtime(), 'd1');
      unawaited(viewModel.load());

      await tester.pumpApp(
        BlocProvider.value(
          value: viewModel,
          child: DealDetailsView(
            paymentsEnabled: true,
            onOpenItem: (_, _) {},
            onOpenChat: (_, _) {},
            onCounter: (_, _) async => false,
            shouldShowSafetyTips: () async => false,
            onOpenCheckout: (_, _) async {},
          ),
        ),
        languageCode: language,
        textScale: 1.6,
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      // Every tappable control is at least the minimum target size.
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.runAsync(viewModel.close);
    });
  }
}

void _noop() {}
