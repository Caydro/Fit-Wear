import 'package:bloc_test/bloc_test.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/email_auth_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/auth/ui/view_models/otp_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/phone_entry_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';

class _MockAuth extends Mock implements AuthRepository;

const _sent = OtpSent(expiresIn: Duration(minutes: 5), resendIn: Duration(seconds: 60));

void main() {
  late _MockAuth auth;

  setUp(() => auth = _MockAuth());

  group('PhoneEntryViewModel', () {
    blocTest<PhoneEntryViewModel, PhoneEntryState>(
      'shows an error for an invalid number without calling the API',
      build: () => PhoneEntryViewModel.signIn(auth),
      act: (vm) async {
        vm.inputChanged('0100');
        await vm.submit();
      },
      verify: (vm) {
        expect(vm.state.showInvalid, isTrue);
        verifyNever(() => auth.sendOtp(any()));
      },
    );

    blocTest<PhoneEntryViewModel, PhoneEntryState>(
      'sends the normalized E.164 number once, even on double tap',
      setUp: () => when(() => auth.sendOtp(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        return const Ok(_sent);
      }),
      build: () => PhoneEntryViewModel.signIn(auth),
      act: (vm) async {
        vm.inputChanged('010 0123 4567');
        await Future.wait([vm.submit(), vm.submit()]);
      },
      verify: (vm) {
        verify(() => auth.sendOtp('+201001234567')).called(1);
        expect(vm.state.status, FormStatus.success);
        expect(vm.state.sentTo, '+201001234567');
      },
    );
  });

  group('OtpViewModel', () {
    test('counts down before resend is allowed', () async {
      final vm = OtpViewModel.signIn(auth, '+201001234567', const Duration(seconds: 2));
      expect(vm.state.secondsUntilResend, 2);
      expect(vm.state.canResend, isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 2100));
      expect(vm.state.canResend, isTrue);
      await vm.close();
    });

    test('a wrong code reports the failure and bumps the attempt counter', () async {
      when(() => auth.verifyOtp(any(), any()))
          .thenAnswer((_) async => const Err(ValidationFailure(message: 'The code is incorrect.')));
      final vm = OtpViewModel.signIn(auth, '+201001234567', Duration.zero);

      await vm.submit('000000');

      expect(vm.state.status, FormStatus.failure);
      expect(vm.state.attempt, 1);
      await vm.close();
    });

    test('a correct code signs in once', () async {
      when(() => auth.verifyOtp(any(), any()))
          .thenAnswer((_) async => Ok(SignInResult(user: testUser(), isNewUser: false)));
      final vm = OtpViewModel.signIn(auth, '+201001234567', Duration.zero);

      await Future.wait([vm.submit('123456'), vm.submit('123456')]);

      expect(vm.state.status, FormStatus.success);
      verify(() => auth.verifyOtp('+201001234567', '123456')).called(1);
      await vm.close();
    });

    test('a rate-limited resend restarts the countdown from Retry-After', () async {
      when(
        () => auth.sendOtp(any()),
      ).thenAnswer((_) async => const Err(RateLimitedFailure(retryAfter: Duration(seconds: 30))));
      final vm = OtpViewModel.signIn(auth, '+201001234567', Duration.zero);

      await vm.resend();

      expect(vm.state.secondsUntilResend, 30);
      expect(vm.state.failure, isA<RateLimitedFailure>());
      await vm.close();
    });
  });

  group('EmailAuthViewModel', () {
    blocTest<EmailAuthViewModel, EmailAuthState>(
      'validates locally before calling the API',
      build: () => EmailAuthViewModel(auth),
      act: (vm) async {
        vm
          ..modeChanged(EmailAuthMode.register)
          ..emailChanged('nope')
          ..passwordChanged('short');
        await vm.submit();
      },
      verify: (vm) {
        expect(vm.state.showErrors, isTrue);
        expect(vm.state.nameError, EmailFieldError.required);
        expect(vm.state.emailError, EmailFieldError.invalidEmail);
        expect(vm.state.passwordError, EmailFieldError.weakPassword);
        verifyNever(
          () => auth.register(
            name: any(named: 'name'),
            email: any(named: 'email'),
            password: any(named: 'password'),
            idempotencyKey: any(named: 'idempotencyKey'),
          ),
        );
      },
    );

    blocTest<EmailAuthViewModel, EmailAuthState>(
      'shows the server error under the right field',
      setUp: () => when(() => auth.login(any(), any())).thenAnswer(
        (_) async => const Err(
          ValidationFailure(
            fieldErrors: {
              'email': ['These credentials do not match our records.'],
            },
          ),
        ),
      ),
      build: () => EmailAuthViewModel(auth),
      act: (vm) async {
        vm
          ..emailChanged(' Mona@Example.com ')
          ..passwordChanged('whatever');
        await vm.submit();
      },
      verify: (vm) {
        verify(() => auth.login('mona@example.com', 'whatever')).called(1);
        expect(vm.state.serverError('email'), 'These credentials do not match our records.');
      },
    );

    test('sign-up retries reuse the same idempotency key', () async {
      final keys = <String>[];
      when(
        () => auth.register(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((invocation) async {
        keys.add(invocation.namedArguments[#idempotencyKey] as String);
        return const Err(NetworkFailure());
      });
      final vm = EmailAuthViewModel(auth)
        ..modeChanged(EmailAuthMode.register)
        ..nameChanged('Mona')
        ..emailChanged('mona@example.com')
        ..passwordChanged('secret123');

      await vm.submit();
      await vm.submit();

      expect(keys, hasLength(2));
      expect(keys.toSet(), hasLength(1));
      await vm.close();
    });
  });
}
