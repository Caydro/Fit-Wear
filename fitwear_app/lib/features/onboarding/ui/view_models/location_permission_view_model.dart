import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/location/data/services/device_location_service.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Where the member is in deciding about location.
enum PermissionStep { asking, requesting, granted, denied }

/// The state of the location page.
class LocationPermissionState extends Equatable {
  const LocationPermissionState({this.step = PermissionStep.asking, this.deniedForever = false});

  final PermissionStep step;
  final bool deniedForever;

  @override
  List<Object?> get props => [step, deniedForever];
}

/// S05: explain why we ask for location, then ask. Refusing leads to the city list.
@injectable
class LocationPermissionViewModel extends Cubit<LocationPermissionState> {
  LocationPermissionViewModel(this._location, this._onboarding)
    : super(const LocationPermissionState());

  final DeviceLocationService _location;
  final OnboardingRepository _onboarding;

  Future<void> allow() async {
    if (state.step == PermissionStep.requesting) return;
    emit(const LocationPermissionState(step: PermissionStep.requesting));
    final access = await _location.requestAccess();
    if (isClosed) return;
    if (access == LocationAccess.granted) {
      await _onboarding.complete();
      if (isClosed) return;
      emit(const LocationPermissionState(step: PermissionStep.granted));
    } else {
      emit(
        LocationPermissionState(
          step: PermissionStep.denied,
          deniedForever: access == LocationAccess.deniedForever,
        ),
      );
    }
  }

  void chooseCityInstead() => emit(const LocationPermissionState(step: PermissionStep.denied));
}
