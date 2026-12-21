import 'package:fit_wear/features/settings/domain/models/app_preferences.dart';

abstract interface class SettingsRepository {
  /// Saved preferences, or defaults based on the device language.
  AppPreferences load({required String deviceLanguageCode});

  Future<void> save(AppPreferences preferences);
}
