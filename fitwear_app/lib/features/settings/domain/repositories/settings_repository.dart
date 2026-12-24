import 'package:fit_wear/features/settings/domain/models/app_preferences.dart';

/// The member's language and appearance.
abstract interface class SettingsRepository {
  /// Saved preferences, or defaults based on the device language.
  AppPreferences load({required String deviceLanguageCode});

  Future<void> save(AppPreferences preferences);
}
