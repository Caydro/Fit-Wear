import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/idempotency_key.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The saved-place form.
class AddressEditState extends Equatable {
  const AddressEditState({
    required this.label,
    this.location,
    this.addressLine = '',
    this.isDefault = false,
    this.status = FormStatus.idle,
    this.failure,
    this.showErrors = false,
  });

  final String label;
  final PickedLocation? location;
  final String addressLine;
  final bool isDefault;
  final FormStatus status;
  final Failure? failure;
  final bool showErrors;

  bool get labelValid => label.trim().isNotEmpty && label.trim().length <= 40;
  bool get canSave => labelValid && location != null;
  bool get isSaving => status == FormStatus.submitting;

  AddressEditState copyWith({
    String? label,
    PickedLocation? location,
    String? addressLine,
    bool? isDefault,
    FormStatus? status,
    Failure? failure,
    bool? showErrors,
  }) => AddressEditState(
    label: label ?? this.label,
    location: location ?? this.location,
    addressLine: addressLine ?? this.addressLine,
    isDefault: isDefault ?? this.isDefault,
    status: status ?? this.status,
    failure: failure,
    showErrors: showErrors ?? this.showErrors,
  );

  @override
  List<Object?> get props => [label, location, addressLine, isDefault, status, failure, showErrors];
}

/// Add or edit a saved place. The point comes from the map picker.
class AddressEditViewModel extends Cubit<AddressEditState> {
  AddressEditViewModel(this._profile, {this.existing, String defaultLabel = ''})
    : super(
        existing == null
            ? AddressEditState(label: defaultLabel)
            : AddressEditState(
                label: existing.label,
                location: PickedLocation(
                  point: GeoPoint(existing.latitude, existing.longitude),
                  area: existing.area,
                  city: existing.city,
                ),
                addressLine: existing.addressLine ?? '',
                isDefault: existing.isDefault,
              ),
      );

  final ProfileRepository _profile;
  final Address? existing;
  final String _idempotencyKey = newIdempotencyKey();

  void labelChanged(String value) => emit(state.copyWith(label: value));
  void addressLineChanged(String value) => emit(state.copyWith(addressLine: value));
  void defaultChanged(bool value) => emit(state.copyWith(isDefault: value));
  void locationPicked(PickedLocation location) => emit(state.copyWith(location: location));

  Future<void> save() async {
    if (state.isSaving) return;
    if (!state.canSave) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: FormStatus.submitting));
    final location = state.location!;
    final draft = AddressDraft(
      label: state.label.trim(),
      latitude: location.point.latitude,
      longitude: location.point.longitude,
      area: location.label,
      addressLine: state.addressLine.trim().isEmpty ? null : state.addressLine.trim(),
      isDefault: state.isDefault,
    );
    final result = existing == null
        ? await _profile.createAddress(draft, idempotencyKey: _idempotencyKey)
        : await _profile.updateAddress(existing!.id, draft);
    if (isClosed) return;
    switch (result) {
      case Ok():
        emit(state.copyWith(status: FormStatus.success));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: failure, showErrors: true));
    }
  }
}
