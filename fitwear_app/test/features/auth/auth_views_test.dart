import 'dart:async';

import 'package:fit_wear/core/config/app_flavor.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/otp_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/session_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/sign_in_hub_view_model.dart';
import 'package:fit_wear/features/auth/ui/views/otp_view.dart';
import 'package:fit_wear/features/auth/ui/views/sign_in_hub_view.dart';
import 'package:fit_wear/features/profile/ui/views/profile_hub_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

class _MockAuth extends Mock implements AuthRepository;

void main() {
  late _MockAuth auth;
  late StreamController<AppUser?> users;

  setUp(() {
    auth = _MockAuth();
    users = StreamController<AppUser?>.broadcast();
    when(() => auth.userChanges).thenAnswer((_) => users.stream);
    when(() => auth.currentUser).thenReturn(null);
  });

  tearDown(() => users.close());

  testWidgets('sign-in hub offers only the providers that are configured', (tester) async {
    when(() => auth.isSocialAvailable(SocialProvider.google)).thenReturn(true);
    when(() => auth.isSocialAvailable(SocialProvider.apple)).thenReturn(false);

    await tester.pumpApp(
      BlocProvider(create: (_) => SignInHubViewModel(auth), child: const SignInHubView()),
    );

    expect(find.text('Continue with phone'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsNothing);
    expect(find.text('Continue with email'), findsOneWidget);
  });

  testWidgets('the code screen shows the number and the resend countdown', (tester) async {
    await tester.pumpApp(
      BlocProvider(
        create: (_) => OtpViewModel.signIn(auth, '+201001234567', const Duration(seconds: 42)),
        child: OtpView(onVerified: (_, _) {}),
      ),
    );

    expect(find.textContaining('+20 100 123 4567'), findsOneWidget);
    expect(find.text('Resend code in 42s'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the profile tab invites guests to sign in', (tester) async {
    final session = SessionViewModel(auth);
    users.add(null);
    await tester.pumpApp(
      BlocProvider.value(
        value: session,
        child: const ProfileHubView(flavor: AppFlavor.prod),
      ),
    );
    await tester.pump();

    expect(find.text('Join FitWear'), findsOneWidget);
    expect(find.text('Sign in or create account'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
    expect(
      find.text('Open design system'),
      findsNothing,
      reason: 'dev tools are hidden in production',
    );
    await tester.runAsync(session.close);
  });

  testWidgets('members see their account and a phone reminder when unverified', (tester) async {
    when(() => auth.currentUser).thenReturn(testUser(phoneVerified: false));
    final session = SessionViewModel(auth);
    await tester.pumpApp(
      BlocProvider.value(
        value: session,
        child: const ProfileHubView(flavor: AppFlavor.dev),
      ),
    );

    expect(find.text('Mona'), findsOneWidget);
    expect(find.text('Verify your phone'), findsOneWidget);
    expect(find.text('My sizes'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sign out'), 200);
    expect(find.text('Sign out'), findsOneWidget);
    await tester.runAsync(session.close);
  });

  testWidgets('the profile tab works in Arabic at 200% text size', (tester) async {
    tester.view.physicalSize = const Size(360 * 3, 720 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    when(() => auth.currentUser).thenReturn(testUser());
    final session = SessionViewModel(auth);

    await tester.pumpApp(
      BlocProvider.value(
        value: session,
        child: const ProfileHubView(flavor: AppFlavor.prod),
      ),
      languageCode: 'ar',
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('مقاساتي'), findsOneWidget);
    await tester.runAsync(session.close);
  });
}
