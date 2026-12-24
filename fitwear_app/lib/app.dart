import 'package:fit_wear/core/di/injection.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_theme.dart';
import 'package:fit_wear/features/auth/ui/view_models/session_view_model.dart';
import 'package:fit_wear/features/chat/ui/view_models/inbox_view_models.dart';
import 'package:fit_wear/features/discovery/ui/view_models/favorite_hearts_view_model.dart';
import 'package:fit_wear/features/settings/domain/models/app_preferences.dart';
import 'package:fit_wear/features/settings/ui/view_models/app_preferences_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget: theme, language, router and the state shared by every page.
class FitWearApp extends StatelessWidget {
  const FitWearApp({
    required this.router,
    required this.preferences,
    required this.session,
    super.key,
  });

  final GoRouter router;
  final AppPreferencesViewModel preferences;
  final SessionViewModel session;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: preferences),
        BlocProvider.value(value: session),
        BlocProvider(create: (_) => getIt<FavoriteHeartsViewModel>()),
        BlocProvider.value(value: getIt<BadgesViewModel>()),
      ],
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
