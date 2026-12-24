import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The document being shown.
class LegalState extends Equatable {
  const LegalState({this.status = LoadStatus.loading, this.document, this.failure});

  final LoadStatus status;
  final LegalDocument? document;
  final Failure? failure;

  @override
  List<Object?> get props => [status, document, failure];
}

/// S12: terms, privacy policy or prohibited items, in the app language.
class LegalViewModel extends Cubit<LegalState> {
  LegalViewModel(this._profile, this.slug) : super(const LegalState());

  final ProfileRepository _profile;
  final String slug;

  Future<void> load() async {
    emit(const LegalState());
    final result = await _profile.legalDocument(slug);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => LegalState(status: LoadStatus.ready, document: value),
      Err(:final failure) => LegalState(status: LoadStatus.failure, failure: failure),
    });
  }
}
