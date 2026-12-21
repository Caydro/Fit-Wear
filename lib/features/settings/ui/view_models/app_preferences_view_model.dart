import 'package:fit_wear/core/services/current_locale.dart';
import 'package:fit_wear/features/settings/domain/models/app_preferences.dart';
import 'package:fit_wear/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// App-wide ViewModel for language and theme, provided above MaterialApp.
class AppPreferencesViewModel extends Cubit<AppPreferences> {
  AppPreferencesViewModel(
    this._repository,
    this._currentLocale, {
    required String deviceLanguageCode,
  }) : super(_repository.load(deviceLanguageCode: deviceLanguageCode)) {
    _currentLocale.languageCode = state.languageCode;
  }

  final SettingsRepository _repository;
  final CurrentLocale _currentLocale;

  Future<void> setLanguage(String languageCode) async {
    if (!AppPreferences.supportedLanguages.contains(languageCode)) return;
    await _update(state.copyWith(languageCode: languageCode));
  }

  Future<void> setTheme(AppThemePreference theme) => _update(state.copyWith(theme: theme));

  Future<void> _update(AppPreferences next) async {
    if (next == state) return;
    _currentLocale.languageCode = next.languageCode;
    emit(next);
    await _repository.save(next);
  }
}
