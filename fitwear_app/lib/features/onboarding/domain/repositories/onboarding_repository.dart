import 'package:fit_wear/features/auth/domain/models/app_user.dart';

/// First-launch state, kept on the device.
abstract interface class OnboardingRepository {
  bool get isCompleted;
  Future<void> complete();

  /// City picked when location access was refused; used as the default area.
  CityRef? get homeCity;
  Future<void> setHomeCity(CityRef city);
}
