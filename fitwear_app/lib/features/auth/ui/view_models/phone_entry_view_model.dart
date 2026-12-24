import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/phone_number.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The phone number form.
class PhoneEntryState extends Equatable {
  const PhoneEntryState({
    this.input = '',
    this.status = FormStatus.idle,
    this.showInvalid = false,
    this.failure,
    this.sentTo,
    this.resendIn,
  });

  final String input;
  final FormStatus status;

  /// Only shown after the member tried to continue.
  final bool showInvalid;
  final Failure? failure;

  /// E.164 number the code was sent to (success).
  final String? sentTo;
  final Duration? resendIn;

  String? get normalized => normalizePhone(input);
  bool get isSubmitting => status == FormStatus.submitting;

  PhoneEntryState copyWith({
    String? input,
    FormStatus? status,
    bool? showInvalid,
    Failure? failure,
    String? sentTo,
    Duration? resendIn,
  }) => PhoneEntryState(
    input: input ?? this.input,
    status: status ?? this.status,
    showInvalid: showInvalid ?? this.showInvalid,
    failure: failure,
    sentTo: sentTo,
    resendIn: resendIn,
  );

  @override
  List<Object?> get props => [input, status, showInvalid, failure, sentTo, resendIn];
}

/// S08: phone number entry, sends the one-time code. Also used by "verify my
/// phone" for signed-in members, with a different [_sendCode].
class PhoneEntryViewModel extends Cubit<PhoneEntryState> {
  PhoneEntryViewModel(this._sendCode) : super(const PhoneEntryState());

  factory PhoneEntryViewModel.signIn(AuthRepository auth) => PhoneEntryViewModel(auth.sendOtp);

  final Future<Result<OtpSent>> Function(String phone) _sendCode;

  void inputChanged(String value) =>
      emit(state.copyWith(input: value, status: FormStatus.idle, showInvalid: false));

  Future<void> submit() async {
    if (state.isSubmitting) return;
    final phone = state.normalized;
    if (phone == null) {
      emit(state.copyWith(showInvalid: true, status: FormStatus.idle));
      return;
    }
    emit(state.copyWith(status: FormStatus.submitting));
    final result = await _sendCode(phone);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: FormStatus.success, sentTo: phone, resendIn: value.resendIn));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: failure));
    }
  }

  /// After navigating to the code screen, so coming back doesn't re-navigate.
  void acknowledge() => emit(state.copyWith(status: FormStatus.idle));
}
