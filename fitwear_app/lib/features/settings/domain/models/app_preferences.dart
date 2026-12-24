import 'package:equatable/equatable.dart';

/// Light, dark, or whatever the phone uses.
enum AppThemePreference { system, light, dark }

/// App-wide user preferences. [languageCode] is `ar` or `en`.
class AppPreferences extends Equatable {
  const AppPreferences({required this.languageCode, this.theme = AppThemePreference.system});

  static const supportedLanguages = ['ar', 'en'];

  final String languageCode;
  final AppThemePreference theme;

  bool get isArabic => languageCode == 'ar';

  AppPreferences copyWith({String? languageCode, AppThemePreference? theme}) =>
      AppPreferences(languageCode: languageCode ?? this.languageCode, theme: theme ?? this.theme);

  @override
  List<Object?> get props => [languageCode, theme];
}
