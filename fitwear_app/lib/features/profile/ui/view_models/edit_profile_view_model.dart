import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// The profile form and the photo upload.
class EditProfileState extends Equatable {
  const EditProfileState({
    required this.user,
    required this.name,
    required this.bio,
    this.city,
    this.cities = const [],
    this.status = FormStatus.idle,
    this.isUploadingAvatar = false,
    this.failure,
    this.showErrors = false,
  });

  final AppUser user;
  final String name;
  final String bio;
  final CityRef? city;
  final List<CityRef> cities;
  final FormStatus status;
  final bool isUploadingAvatar;
  final Failure? failure;
  final bool showErrors;

  static const maxBio = 300;

  bool get nameValid => name.trim().length >= 2 && name.trim().length <= 80;
  bool get isSaving => status == FormStatus.submitting;
  bool get hasChanges =>
      name.trim() != (user.name ?? '') ||
      bio.trim() != (user.bio ?? '') ||
      city?.id != user.city?.id;

  String? serverError(String field) =>
      failure is ValidationFailure ? (failure! as ValidationFailure).firstErrorFor(field) : null;

  EditProfileState copyWith({
    AppUser? user,
    String? name,
    String? bio,
    CityRef? city,
    bool clearCity = false,
    List<CityRef>? cities,
    FormStatus? status,
    bool? isUploadingAvatar,
    Failure? failure,
    bool? showErrors,
  }) => EditProfileState(
    user: user ?? this.user,
    name: name ?? this.name,
    bio: bio ?? this.bio,
    city: clearCity ? null : (city ?? this.city),
    cities: cities ?? this.cities,
    status: status ?? this.status,
    isUploadingAvatar: isUploadingAvatar ?? this.isUploadingAvatar,
    failure: failure,
    showErrors: showErrors ?? this.showErrors,
  );

  @override
  List<Object?> get props => [
    user,
    name,
    bio,
    city,
    cities,
    status,
    isUploadingAvatar,
    failure,
    showErrors,
  ];
}

/// S45: name, bio, city and photo.
@injectable
class EditProfileViewModel extends Cubit<EditProfileState> {
  EditProfileViewModel(this._profile, this._catalog, this._picker, AuthRepository auth)
    : super(
        EditProfileState(
          user: auth.currentUser!,
          name: auth.currentUser!.name ?? '',
          bio: auth.currentUser!.bio ?? '',
          city: auth.currentUser!.city,
        ),
      );

  final ProfileRepository _profile;
  final CatalogRepository _catalog;
  final ImagePickerService _picker;

  Future<void> loadCities() async {
    final result = await _catalog.cities();
    if (isClosed) return;
    if (result case Ok(:final value)) emit(state.copyWith(cities: value));
  }

  void nameChanged(String value) => emit(state.copyWith(name: value));
  void bioChanged(String value) => emit(state.copyWith(bio: value));
  void cityChanged(CityRef? city) => emit(state.copyWith(city: city, clearCity: city == null));

  Future<void> changeAvatar(ImageSourceKind source) async {
    if (state.isUploadingAvatar) return;
    final path = await _picker.pick(source, maxSize: 1024);
    if (path == null || isClosed) return;
    emit(state.copyWith(isUploadingAvatar: true));
    _applyUser(await _profile.uploadAvatar(path));
  }

  Future<void> removeAvatar() async {
    if (state.isUploadingAvatar) return;
    emit(state.copyWith(isUploadingAvatar: true));
    _applyUser(await _profile.removeAvatar());
  }

  void _applyUser(Result<AppUser> result) {
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(user: value, isUploadingAvatar: false));
      case Err(:final failure):
        emit(state.copyWith(isUploadingAvatar: false, failure: failure));
    }
  }

  Future<void> save() async {
    if (state.isSaving) return;
    if (!state.nameValid) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: FormStatus.submitting));
    final result = await _profile.updateProfile(
      name: state.name.trim(),
      bio: state.bio.trim(),
      cityId: state.city?.id,
      clearCity: state.city == null,
    );
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(user: value, status: FormStatus.success));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: failure, showErrors: true));
    }
  }
}
