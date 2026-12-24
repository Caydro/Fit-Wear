import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The code screen: checking, wrong code, and the countdown to a new one.
class OtpState extends Equatable {
  const OtpState({
    required this.phone,
    this.status = FormStatus.idle,
    this.failure,
    this.secondsUntilResend = 0,
    this.isResending = false,
    this.result,
    this.attempt = 0,
  });

  final String phone;
  final FormStatus status;
  final Failure? failure;
  final int secondsUntilResend;
  final bool isResending;
  final SignInResult? result;

  /// Bumped on every failed attempt so the View can clear the boxes.
  final int attempt;

  bool get canResend => secondsUntilResend == 0 && !isResending;

  OtpState copyWith({
    FormStatus? status,
    Failure? failure,
    int? secondsUntilResend,
    bool? isResending,
    SignInResult? result,
    int? attempt,
  }) => OtpState(
    phone: phone,
    status: status ?? this.status,
    failure: failure,
    secondsUntilResend: secondsUntilResend ?? this.secondsUntilResend,
    isResending: isResending ?? this.isResending,
    result: result ?? this.result,
    attempt: attempt ?? this.attempt,
  );

  @override
  List<Object?> get props => [
    phone,
    status,
    failure,
    secondsUntilResend,
    isResending,
    result,
    attempt,
  ];
}

/// S09: enter the code. Verifying signs the member in (or creates the account).
/// The same screen verifies a new phone for a signed-in member when
/// different `verify`/`sendCode` functions are given.
class OtpViewModel extends Cubit<OtpState> {
  OtpViewModel({
    required String phone,
    required Duration resendIn,
    required this._verify,
    required this._sendCode,
  }) : super(OtpState(phone: phone)) {
    _startCountdown(resendIn);
  }

  /// Sign-in flow.
  factory OtpViewModel.signIn(AuthRepository auth, String phone, Duration resendIn) => OtpViewModel(
    phone: phone,
    resendIn: resendIn,
    verify: auth.verifyOtp,
    sendCode: auth.sendOtp,
  );

  final Future<Result<SignInResult>> Function(String phone, String code) _verify;
  final Future<Result<OtpSent>> Function(String phone) _sendCode;
  Timer? _timer;

  Future<void> submit(String code) async {
    if (state.status == FormStatus.submitting || state.status == FormStatus.success) return;
    emit(state.copyWith(status: FormStatus.submitting));
    final result = await _verify(state.phone, code);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: FormStatus.success, result: value));
      case Err(:final failure):
        emit(
          state.copyWith(status: FormStatus.failure, failure: failure, attempt: state.attempt + 1),
        );
    }
  }

  Future<void> resend() async {
    if (!state.canResend) return;
    emit(state.copyWith(isResending: true));
    final result = await _sendCode(state.phone);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(isResending: false, status: FormStatus.idle));
        _startCountdown(value.resendIn);
      case Err(:final failure):
        emit(state.copyWith(isResending: false, status: FormStatus.failure, failure: failure));
        if (failure case RateLimitedFailure(:final retryAfter?)) _startCountdown(retryAfter);
    }
  }

  void _startCountdown(Duration duration) {
    _timer?.cancel();
    if (duration <= Duration.zero) return;
    emit(state.copyWith(secondsUntilResend: duration.inSeconds, failure: state.failure));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) return timer.cancel();
      final next = state.secondsUntilResend - 1;
      emit(state.copyWith(secondsUntilResend: next < 0 ? 0 : next, failure: state.failure));
      if (next <= 0) timer.cancel();
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
