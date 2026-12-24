import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/idempotency_key.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Signing in to an account, or creating one.
enum EmailAuthMode { signIn, register }

/// Client-side checks, mirrored from the API rules (the API still validates).
enum EmailFieldError { required, invalidEmail, nameTooShort, weakPassword }

/// The email form and its field errors.
class EmailAuthState extends Equatable {
  const EmailAuthState({
    this.mode = EmailAuthMode.signIn,
    this.name = '',
    this.email = '',
    this.password = '',
    this.status = FormStatus.idle,
    this.showErrors = false,
    this.failure,
    this.result,
  });

  final EmailAuthMode mode;
  final String name;
  final String email;
  final String password;
  final FormStatus status;
  final bool showErrors;
  final Failure? failure;
  final SignInResult? result;

  bool get isSubmitting => status == FormStatus.submitting;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _passwordPattern = RegExp(r'^(?=.*[A-Za-z])(?=.*\d).{8,}$');

  EmailFieldError? get nameError => mode == EmailAuthMode.register && name.trim().length < 2
      ? (name.trim().isEmpty ? EmailFieldError.required : EmailFieldError.nameTooShort)
      : null;

  EmailFieldError? get emailError => email.trim().isEmpty
      ? EmailFieldError.required
      : (_emailPattern.hasMatch(email.trim()) ? null : EmailFieldError.invalidEmail);

  EmailFieldError? get passwordError => password.isEmpty
      ? EmailFieldError.required
      : (mode == EmailAuthMode.register && !_passwordPattern.hasMatch(password)
            ? EmailFieldError.weakPassword
            : null);

  bool get isValid => nameError == null && emailError == null && passwordError == null;

  /// Server message for a field, shown under it.
  String? serverError(String field) =>
      failure is ValidationFailure ? (failure! as ValidationFailure).firstErrorFor(field) : null;

  EmailAuthState copyWith({
    EmailAuthMode? mode,
    String? name,
    String? email,
    String? password,
    FormStatus? status,
    bool? showErrors,
    Failure? failure,
    SignInResult? result,
  }) => EmailAuthState(
    mode: mode ?? this.mode,
    name: name ?? this.name,
    email: email ?? this.email,
    password: password ?? this.password,
    status: status ?? this.status,
    showErrors: showErrors ?? this.showErrors,
    failure: failure,
    result: result,
  );

  @override
  List<Object?> get props => [mode, name, email, password, status, showErrors, failure, result];
}

/// S10: email sign-in and sign-up on one screen.
@injectable
class EmailAuthViewModel extends Cubit<EmailAuthState> {
  EmailAuthViewModel(this._auth) : super(const EmailAuthState());

  final AuthRepository _auth;

  /// One key per sign-up attempt, reused by automatic retries.
  String _registerKey = newIdempotencyKey();

  void modeChanged(EmailAuthMode mode) =>
      emit(state.copyWith(mode: mode, showErrors: false, status: FormStatus.idle));
  void nameChanged(String value) => emit(state.copyWith(name: value));
  void emailChanged(String value) => emit(state.copyWith(email: value));
  void passwordChanged(String value) => emit(state.copyWith(password: value));

  Future<void> submit() async {
    if (state.isSubmitting) return;
    if (!state.isValid) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: FormStatus.submitting, showErrors: true));
    final email = state.email.trim().toLowerCase();
    final result = state.mode == EmailAuthMode.signIn
        ? await _auth.login(email, state.password)
        : await _auth.register(
            name: state.name.trim(),
            email: email,
            password: state.password,
            idempotencyKey: _registerKey,
          );
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: FormStatus.success, result: value));
      case Err(:final failure):
        if (failure is ValidationFailure) _registerKey = newIdempotencyKey();
        emit(state.copyWith(status: FormStatus.failure, failure: failure));
    }
  }
}
