import 'package:fit_wear/core/services/current_locale.dart';
import 'package:fit_wear/core/storage/key_value_store.dart';
import 'package:fit_wear/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:fit_wear/features/settings/domain/models/app_preferences.dart';
import 'package:fit_wear/features/settings/ui/view_models/app_preferences_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  String? getString(String key) => values[key];

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  Future<void> setString(String key, String value) async => values[key] = value;
}

void main() {
  test('first launch follows an English device, otherwise Arabic', () {
    final repository = SettingsRepositoryImpl(_MemoryStore());
    expect(repository.load(deviceLanguageCode: 'en').languageCode, 'en');
    expect(repository.load(deviceLanguageCode: 'fr').languageCode, 'ar');
  });

  test('changes are saved, applied to the network locale, and restored', () async {
    final store = _MemoryStore();
    final locale = CurrentLocale();
    final viewModel = AppPreferencesViewModel(
      SettingsRepositoryImpl(store),
      locale,
      deviceLanguageCode: 'ar',
    );

    await viewModel.setLanguage('en');
    await viewModel.setTheme(AppThemePreference.dark);
    await viewModel.setLanguage('fr'); // unsupported: ignored

    expect(
      viewModel.state,
      const AppPreferences(languageCode: 'en', theme: AppThemePreference.dark),
    );
    expect(locale.languageCode, 'en');
    expect(
      SettingsRepositoryImpl(store).load(deviceLanguageCode: 'ar'),
      const AppPreferences(languageCode: 'en', theme: AppThemePreference.dark),
    );
    await viewModel.close();
  });
}
