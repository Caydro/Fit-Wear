import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// First the email address, then the code with a new password.
enum ForgotStep { email, code }

/// Where the member is in setting a new password.
class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.step = ForgotStep.email,
    this.email = '',
    this.code = '',
    this.password = '',
    this.status = FormStatus.idle,
    this.failure,
    this.result,
  });

  final ForgotStep step;
  final String email;
  final String code;
  final String password;
  final FormStatus status;
  final Failure? failure;
  final SignInResult? result;

  bool get isSubmitting => status == FormStatus.submitting;
  bool get emailValid => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
  bool get codeValid => RegExp(r'^\d{6}$').hasMatch(code);
  bool get passwordValid => RegExp(r'^(?=.*[A-Za-z])(?=.*\d).{8,}$').hasMatch(password);

  String? serverError(String field) =>
      failure is ValidationFailure ? (failure! as ValidationFailure).firstErrorFor(field) : null;

  ForgotPasswordState copyWith({
    ForgotStep? step,
    String? email,
    String? code,
    String? password,
    FormStatus? status,
    Failure? failure,
    SignInResult? result,
  }) => ForgotPasswordState(
    step: step ?? this.step,
    email: email ?? this.email,
    code: code ?? this.code,
    password: password ?? this.password,
    status: status ?? this.status,
    failure: failure,
    result: result,
  );

  @override
  List<Object?> get props => [step, email, code, password, status, failure, result];
}

/// Reset by a 6-digit code sent by email, then a new password.
@injectable
class ForgotPasswordViewModel extends Cubit<ForgotPasswordState> {
  ForgotPasswordViewModel(this._auth) : super(const ForgotPasswordState());

  final AuthRepository _auth;

  void emailChanged(String value) => emit(state.copyWith(email: value));
  void codeChanged(String value) => emit(state.copyWith(code: value));
  void passwordChanged(String value) => emit(state.copyWith(password: value));
  void backToEmail() => emit(state.copyWith(step: ForgotStep.email, status: FormStatus.idle));

  Future<void> sendCode() async {
    if (state.isSubmitting || !state.emailValid) return;
    emit(state.copyWith(status: FormStatus.submitting));
    final result = await _auth.forgotPassword(state.email.trim().toLowerCase());
    if (isClosed) return;
    switch (result) {
      case Ok():
        emit(state.copyWith(step: ForgotStep.code, status: FormStatus.idle));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: failure));
    }
  }

  Future<void> reset() async {
    if (state.isSubmitting || !state.codeValid || !state.passwordValid) return;
    emit(state.copyWith(status: FormStatus.submitting));
    final result = await _auth.resetPassword(
      email: state.email.trim().toLowerCase(),
      code: state.code,
      password: state.password,
    );
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: FormStatus.success, result: value));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: failure));
    }
  }
}
