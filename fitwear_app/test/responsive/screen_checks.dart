import 'package:fit_wear/app.dart';
import 'package:fit_wear/core/di/injection.dart';
import 'package:fit_wear/features/wallet/data/wallet_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'app_harness.dart';

/// Set to save a picture of every screen next to this file:
/// `flutter test --update-goldens --dart-define=SHOTS=true test/responsive`
const _saveShots = bool.fromEnvironment('SHOTS');

/// Opens every screen of the real app on [cases] and fails on any overflow or framework error.
void checkScreens(List<(Device device, String language, double textScale)> cases) {
  setUpAll(() async {
    // A tap that lands on nothing must not pass quietly.
    WidgetController.hitTestWarningShouldBeFatal = true;
    await AppHarness.loadFonts();
  });

  for (final (device, language, scale) in cases) {
    final name = '${device.name}_$language${scale == 1 ? '' : '_large'}';

    Future<void> picture(String screen) async {
      if (!_saveShots) return;
      await expectLater(find.byType(FitWearApp), matchesGoldenFile('shots/$name/$screen.png'));
    }

    Future<void> visit(AppHarness app, Map<String, (String, Object?)> screens) async {
      for (final MapEntry(key: screen, value: (location, extra)) in screens.entries) {
        await app.open(screen, location, extra: extra);
        await picture(screen);
      }
    }

    Future<void> finish(AppHarness app) async {
      await app.stop();
      expect(app.problems, isEmpty, reason: app.problems.join('\n'));
    }

    testWidgets('member screens fit: $name', (tester) async {
      final app = await AppHarness.start(
        tester,
        device: device,
        language: language,
        textScale: scale,
      );
      final id = app.fixtures.id;
      final wallet = (await app.wait(getIt<WalletRepository>().summary())).valueOrNull;
      await visit(app, {
        'home': ('/home', null),
        'search': ('/search', null),
        'results': ('/results', null),
        'inbox': ('/deals', null),
        'profile': ('/profile', null),
        'item': ('/items/${id('item')}', null),
        'item_own': ('/items/${id('own_item')}', null),
        'item_edit': ('/items/${id('own_item')}/edit', null),
        'sell': ('/sell', null),
        'chat': ('/chats/${id('chat')}', null),
        'offer': ('/items/${id('priced')}/deal?kind=offer', null),
        'exchange': ('/items/${id('item')}/deal?kind=exchange', null),
        'deal_exchange': ('/deals/${id('exchange')}', null),
        'deal_incoming': ('/deals/${id('incoming')}', null),
        'deal_unpaid': ('/deals/${id('unpaid')}', null),
        'deal_shipped': ('/deals/${id('shipped')}', null),
        'deal_disputed': ('/deals/${id('disputed')}', null),
        'deal_completed': ('/deals/${id('completed')}', null),
        'seller': ('/users/${id('seller')}', null),
        'reviews': ('/users/${id('me')}/reviews', null),
        'notifications': ('/notifications', null),
        'favorites': ('/favorites', null),
        'saved_searches': ('/saved-searches', null),
        'map': ('/map', null),
        'location_picker': ('/location-picker', null),
        'meeting_picker': ('/chats/${id('chat')}/meeting-place', null),
        'edit_profile': ('/profile/edit', null),
        'listings': ('/profile/listings', null),
        'wallet': ('/profile/wallet', null),
        'withdraw': ('/profile/wallet/withdraw', wallet),
        'invoices': ('/profile/invoices', null),
        'blocked': ('/profile/blocked', null),
        'sizes': ('/profile/sizes', null),
        'places': ('/profile/places', null),
        'place_edit': ('/profile/places/edit', null),
        'verify_phone': ('/profile/verify-phone', null),
        'verify_code': ('/profile/verify-phone/code?phone=%2B201000000001', null),
        'settings': ('/profile/settings', null),
        'delete_account': ('/profile/settings/delete-account', null),
        'legal': ('/legal/terms', null),
      });
      await finish(app);
    });

    testWidgets('sheets, steps and panes fit: $name', (tester) async {
      final app = await AppHarness.start(
        tester,
        device: device,
        language: language,
        textScale: scale,
      );
      await app.open('results', '/results');
      await app.tap('filters', find.widgetWithIcon(FilterChip, Icons.tune_rounded));
      await picture('filters');

      await app.open('edit', '/items/${app.fixtures.id('own_item')}/edit');
      for (final step in ['size', 'deal', 'location', 'review']) {
        // The last filled button is always "Next".
        await app.tap('edit_$step', find.byType(FilledButton).last);
        await picture('edit_$step');
      }

      await app.open('inbox', '/deals');
      await app.tap('inbox_chat', find.byType(ListTile).first);
      await picture('inbox_chat');

      await app.open('incoming', '/deals/${app.fixtures.id('incoming')}');
      await picture('deal_incoming_again');
      await finish(app);
    });

    testWidgets('guest screens fit: $name', (tester) async {
      final app = await AppHarness.start(
        tester,
        device: device,
        language: language,
        textScale: scale,
        signedIn: false,
      );
      await visit(app, {
        'onboarding': ('/onboarding', null),
        'onboarding_location': ('/onboarding/location', null),
        'onboarding_city': ('/onboarding/city', null),
        'sign_in': ('/auth', null),
        'sign_in_phone': ('/auth/phone', null),
        'sign_in_code': ('/auth/code?phone=%2B201000000001', null),
        'sign_in_email': ('/auth/email', null),
        'forgot_password': ('/auth/forgot', null),
        'guest_profile': ('/profile', null),
        'guest_inbox': ('/deals', null),
        'update': ('/update', null),
        'maintenance': ('/maintenance', null),
      });
      await finish(app);
    });
  }
}
