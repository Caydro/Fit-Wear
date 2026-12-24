import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// The delete-account form and the data copy.
class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    required this.needsPassword,
    this.password = '',
    this.confirmed = false,
    this.status = FormStatus.idle,
    this.failure,
    this.export,
    this.isRequestingExport = false,
    this.exportFailure,
  });

  final bool needsPassword;
  final String password;
  final bool confirmed;
  final FormStatus status;
  final Failure? failure;
  final DataExport? export;
  final bool isRequestingExport;
  final Failure? exportFailure;

  bool get canDelete => confirmed && (!needsPassword || password.isNotEmpty);
  bool get isDeleting => status == FormStatus.submitting;

  String? get passwordError => failure is ValidationFailure
      ? (failure! as ValidationFailure).firstErrorFor('password')
      : null;

  DeleteAccountState copyWith({
    String? password,
    bool? confirmed,
    FormStatus? status,
    Failure? failure,
    DataExport? export,
    bool? isRequestingExport,
    Failure? exportFailure,
  }) => DeleteAccountState(
    needsPassword: needsPassword,
    password: password ?? this.password,
    confirmed: confirmed ?? this.confirmed,
    status: status ?? this.status,
    failure: failure,
    export: export ?? this.export,
    isRequestingExport: isRequestingExport ?? this.isRequestingExport,
    exportFailure: exportFailure,
  );

  @override
  List<Object?> get props => [
    needsPassword,
    password,
    confirmed,
    status,
    failure,
    export,
    isRequestingExport,
    exportFailure,
  ];
}

/// S50: download your data, then delete the account for good.
@injectable
class DeleteAccountViewModel extends Cubit<DeleteAccountState> {
  DeleteAccountViewModel(this._profile, AuthRepository auth)
    : super(DeleteAccountState(needsPassword: auth.currentUser?.hasPassword ?? false));

  final ProfileRepository _profile;

  Future<void> loadExport() async {
    final result = await _profile.latestExport();
    if (isClosed) return;
    if (result case Ok(value: final export?)) emit(state.copyWith(export: export));
  }

  Future<void> requestExport() async {
    if (state.isRequestingExport) return;
    emit(state.copyWith(isRequestingExport: true));
    final result = await _profile.requestExport();
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(isRequestingExport: false, export: value));
      case Err(:final failure):
        emit(state.copyWith(isRequestingExport: false, exportFailure: failure));
    }
  }

  void passwordChanged(String value) => emit(state.copyWith(password: value));
  void confirmedChanged(bool value) => emit(state.copyWith(confirmed: value));

  Future<void> delete() async {
    if (state.isDeleting || !state.canDelete) return;
    emit(state.copyWith(status: FormStatus.submitting));
    final result = await _profile.deleteAccount(
      password: state.needsPassword ? state.password : null,
    );
    if (isClosed) return;
    switch (result) {
      case Ok():
        emit(state.copyWith(status: FormStatus.success));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: failure));
    }
  }
}
