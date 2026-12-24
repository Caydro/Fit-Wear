import 'package:fit_wear/core/di/injection.dart';
import 'package:fit_wear/core/widgets/user_text.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/chat/ui/views/chat_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';
import 'app_harness.dart';

/// What changes between device sizes, beyond "it fits".
void main() {
  setUpAll(AppHarness.loadFonts);

  testWidgets('phones get a bottom bar, tablets a side rail, and turning keeps the page', (
    tester,
  ) async {
    final app = await AppHarness.start(tester, device: Device.foldable);
    await app.open('home', '/home');
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await app.tap('new', find.text('New'));

    tester.view.physicalSize = Size(Device.phone.width, Device.phone.height);
    await app.settle();

    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      DefaultTabController.of(tester.element(find.byType(TabBarView))).index,
      1,
      reason: 'the open tab survives the turn',
    );
    await app.stop();
    expect(app.problems, isEmpty);
  });

  testWidgets('tablets open a chat beside the inbox, phones on its own page', (tester) async {
    final app = await AppHarness.start(tester, device: Device.tabletLandscape);
    await app.open('inbox', '/deals');
    expect(find.text('Pick a chat'), findsOneWidget);

    await app.tap('chat', find.byType(ListTile).last);
    expect(find.byType(ChatView), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget, reason: 'the list stays');
    await app.stop();

    final phone = await AppHarness.start(tester, device: Device.phone);
    await phone.open('inbox', '/deals');
    await phone.tap('chat', find.byType(ListTile).first);
    expect(find.byType(ChatView), findsOneWidget);
    expect(find.text('Messages'), findsNothing);
    await phone.stop();
  });

  testWidgets('the price is visible at once on a phone held sideways', (tester) async {
    final app = await AppHarness.start(tester, device: Device.phoneLandscape);
    await app.open('item', '/items/${app.fixtures.id('item')}');

    expect(find.textContaining('250').hitTestable(), findsWidgets);
    await app.stop();
  });

  testWidgets('a link to another deal shows that deal', (tester) async {
    final app = await AppHarness.start(tester, device: Device.phone);
    await app.open('first', '/deals/${app.fixtures.id('disputed')}');
    expect(find.text('In dispute'), findsOneWidget);
    await app.open('second', '/deals/${app.fixtures.id('completed')}');
    expect(find.text('Completed'), findsOneWidget);

    // Opened from a link, so there is nothing to go back to: Home is offered instead.
    await app.tap('home', find.byTooltip('Home'));
    expect(find.text('Nearby'), findsOneWidget);
    await app.stop();
  });

  testWidgets('a link that starts the app restores the session, then opens the page', (
    tester,
  ) async {
    final id = Fixtures.load().id('chat');
    final app = await AppHarness.start(tester, device: Device.phone, link: '/chats/$id');

    expect(getIt<AuthRepository>().currentUser, isNotNull);
    expect(find.byType(ChatView), findsOneWidget);
    await app.stop();
    expect(app.problems, isEmpty);
  });

  testWidgets('Profile and Settings end with the credit line', (tester) async {
    final app = await AppHarness.start(tester, device: Device.phone);
    for (final page in ['/profile', '/profile/settings']) {
      await app.open(page, page);
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await app.settle();
      expect(find.text('v1 made by caydro').hitTestable(), findsOneWidget, reason: page);
    }
    await app.stop();
  });

  testWidgets('guests can open the inbox tab and leave the sign-in page', (tester) async {
    final app = await AppHarness.start(tester, device: Device.phone, signedIn: false);
    await app.open('inbox', '/deals');
    expect(find.byType(NavigationBar), findsOneWidget);

    await app.open('sign in', '/auth');
    await app.tap('home', find.byTooltip('Home'));
    expect(find.text('Nearby'), findsOneWidget);
    await app.stop();
  });

  testWidgets('member text reads in its own direction inside the Arabic app', (tester) async {
    await tester.pumpApp(const UserText('No stains.'), languageCode: 'ar');
    final text = tester.widget<Text>(find.text('No stains.'));
    expect(text.textDirection, TextDirection.ltr);
    expect(text.textAlign, TextAlign.right);
  });
}
