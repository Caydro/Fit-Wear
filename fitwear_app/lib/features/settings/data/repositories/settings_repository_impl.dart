import 'package:fit_wear/core/storage/key_value_store.dart';
import 'package:fit_wear/features/settings/domain/models/app_preferences.dart';
import 'package:fit_wear/features/settings/domain/repositories/settings_repository.dart';
import 'package:injectable/injectable.dart';

/// Keeps language and appearance on the phone.
@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._store);

  static const _languageKey = 'settings.language';
  static const _themeKey = 'settings.theme';

  final KeyValueStore _store;

  @override
  AppPreferences load({required String deviceLanguageCode}) {
    final saved = _store.getString(_languageKey);
    final language = AppPreferences.supportedLanguages.contains(saved)
        ? saved!
        // First launch: follow the device if it's English, otherwise Arabic (main market).
        : (deviceLanguageCode == 'en' ? 'en' : 'ar');
    final theme = AppThemePreference.values.firstWhere(
      (value) => value.name == _store.getString(_themeKey),
      orElse: () => AppThemePreference.system,
    );
    return AppPreferences(languageCode: language, theme: theme);
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    await _store.setString(_languageKey, preferences.languageCode);
    await _store.setString(_themeKey, preferences.theme.name);
  }
}
