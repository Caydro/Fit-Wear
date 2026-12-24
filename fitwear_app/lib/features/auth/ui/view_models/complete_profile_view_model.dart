import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// What a new member filled in so far.
class CompleteProfileState extends Equatable {
  const CompleteProfileState({
    this.name = '',
    this.acceptedTerms = false,
    this.documents = const [],
    this.loadStatus = FormStatus.submitting,
    this.status = FormStatus.idle,
    this.failure,
    this.showErrors = false,
  });

  final String name;
  final bool acceptedTerms;

  /// Current terms and privacy policy (their versions are what gets accepted).
  final List<LegalDocument> documents;
  final FormStatus loadStatus;
  final FormStatus status;
  final Failure? failure;
  final bool showErrors;

  bool get nameValid => name.trim().length >= 2 && name.trim().length <= 80;
  bool get canSubmit => nameValid && acceptedTerms && documents.isNotEmpty;
  bool get isSubmitting => status == FormStatus.submitting;

  CompleteProfileState copyWith({
    String? name,
    bool? acceptedTerms,
    List<LegalDocument>? documents,
    FormStatus? loadStatus,
    FormStatus? status,
    Failure? failure,
    bool? showErrors,
  }) => CompleteProfileState(
    name: name ?? this.name,
    acceptedTerms: acceptedTerms ?? this.acceptedTerms,
    documents: documents ?? this.documents,
    loadStatus: loadStatus ?? this.loadStatus,
    status: status ?? this.status,
    failure: failure,
    showErrors: showErrors ?? this.showErrors,
  );

  @override
  List<Object?> get props => [
    name,
    acceptedTerms,
    documents,
    loadStatus,
    status,
    failure,
    showErrors,
  ];
}

/// S11: name + acceptance of the terms and privacy policy (stored with versions).
@injectable
class CompleteProfileViewModel extends Cubit<CompleteProfileState> {
  CompleteProfileViewModel(this._profile) : super(const CompleteProfileState());

  final ProfileRepository _profile;

  Future<void> load({String? initialName}) async {
    emit(state.copyWith(name: initialName ?? state.name, loadStatus: FormStatus.submitting));
    final results = await Future.wait([
      _profile.legalDocument(LegalSlugs.terms),
      _profile.legalDocument(LegalSlugs.privacy),
    ]);
    if (isClosed) return;
    final failure = results.map((r) => r.failureOrNull).whereType<Failure>().firstOrNull;
    emit(
      failure != null
          ? state.copyWith(loadStatus: FormStatus.failure, failure: failure)
          : state.copyWith(
              loadStatus: FormStatus.success,
              documents: [for (final r in results) r.valueOrNull!],
            ),
    );
  }

  void nameChanged(String value) => emit(state.copyWith(name: value));
  void acceptedChanged(bool value) => emit(state.copyWith(acceptedTerms: value));

  Future<void> submit() async {
    if (state.isSubmitting) return;
    if (!state.canSubmit) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: FormStatus.submitting));
    final updated = await _profile.updateProfile(name: state.name.trim());
    if (isClosed) return;
    if (updated case Err(:final failure)) {
      emit(state.copyWith(status: FormStatus.failure, failure: failure));
      return;
    }
    final accepted = await _profile.acceptDocuments(state.documents);
    if (isClosed) return;
    switch (accepted) {
      case Ok():
        emit(state.copyWith(status: FormStatus.success));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: failure));
    }
  }
}
