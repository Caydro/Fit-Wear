import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/onboarding/ui/widgets/intro_animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('AppButton', () {
    testWidgets('fires once per tap when idle', (tester) async {
      var taps = 0;
      await tester.pumpApp(AppButton(label: 'Buy', onPressed: () => taps++));
      await tester.tap(find.text('Buy'));
      expect(taps, 1);
    });

    testWidgets('shows the brand loader and ignores taps while loading', (tester) async {
      var taps = 0;
      await tester.pumpApp(AppButton(label: 'Buy', isLoading: true, onPressed: () => taps++));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(FwLoader), findsOneWidget);
      await tester.tap(find.byType(FilledButton), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('meets the 48 dp minimum tap size', (tester) async {
      await tester.pumpApp(AppButton(label: 'Ok', expand: false, onPressed: () {}));
      final size = tester.getSize(find.byType(FilledButton));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    });
  });

  group('State views', () {
    testWidgets('ErrorView shows a localized message and retries', (tester) async {
      var retried = false;
      await tester.pumpApp(
        ErrorView(failure: const NetworkFailure(), onRetry: () => retried = true),
      );

      expect(find.textContaining('No internet connection'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(retried, isTrue);
    });

    testWidgets('ErrorView prefers the server message for validation errors', (tester) async {
      await tester.pumpApp(const ErrorView(failure: ValidationFailure(message: 'Server says no')));
      expect(find.text('Server says no'), findsOneWidget);
    });

    testWidgets('ErrorView is localized in Arabic and laid out right-to-left', (tester) async {
      await tester.pumpApp(
        ErrorView(failure: const NetworkFailure(), onRetry: () {}),
        languageCode: 'ar',
      );
      expect(find.text('حاول مرة أخرى'), findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(ErrorView))), TextDirection.rtl);
    });

    testWidgets('EmptyView survives 200% text in Arabic without overflow', (tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        EmptyView(
          title: 'لا توجد قطع قريبة بعد',
          message: 'وسّع المسافة لترى ملابس أكثر حولك.',
          actionLabel: 'وسّع المسافة',
          onAction: () {},
        ),
        languageCode: 'ar',
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Brand motion', () {
    testWidgets('FwLoader announces itself to screen readers', (tester) async {
      await tester.pumpApp(const FwLoader());
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    });

    testWidgets('intro finishes within 2 seconds and shows the wordmark', (tester) async {
      await tester.pumpApp(const Center(child: IntroAnimation()));
      await tester.pump(const Duration(milliseconds: 1900));
      expect(find.byType(Image), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('intro skips motion when reduce motion is on', (tester) async {
      await tester.pumpApp(const Center(child: IntroAnimation()), disableAnimations: true);
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
