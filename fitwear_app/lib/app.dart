import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_theme.dart';
import 'package:fit_wear/features/settings/domain/models/app_preferences.dart';
import 'package:fit_wear/features/settings/ui/view_models/app_preferences_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FitWearApp extends StatelessWidget {
  const FitWearApp({required this.router, required this.preferences, super.key});

  final GoRouter router;
  final AppPreferencesViewModel preferences;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: preferences,
      child: BlocBuilder<AppPreferencesViewModel, AppPreferences>(
        builder: (context, prefs) => MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appName,
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          locale: Locale(prefs.languageCode),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: AppTheme.light(isArabic: prefs.isArabic),
          darkTheme: AppTheme.dark(isArabic: prefs.isArabic),
          themeMode: switch (prefs.theme) {
            AppThemePreference.system => ThemeMode.system,
            AppThemePreference.light => ThemeMode.light,
            AppThemePreference.dark => ThemeMode.dark,
          },
        ),
      ),
    );
  }
}
