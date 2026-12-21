import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension PumpApp on WidgetTester {
  /// Pumps [widget] inside a themed, localized MaterialApp.
  Future<void> pumpApp(
    Widget widget, {
    String languageCode = 'en',
    ThemeMode themeMode = ThemeMode.light,
    double textScale = 1,
    bool disableAnimations = false,
  }) {
    final isArabic = languageCode == 'ar';
    return pumpWidget(
      MaterialApp(
        locale: Locale(languageCode),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: AppTheme.light(isArabic: isArabic),
        darkTheme: AppTheme.dark(isArabic: isArabic),
        themeMode: themeMode,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
          ),
          child: child!,
        ),
        home: Scaffold(body: widget),
      ),
    );
  }
}
