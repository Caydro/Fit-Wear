import 'dart:async';

import 'package:fit_wear/app.dart';
import 'package:fit_wear/core/config/app_flavor.dart';
import 'package:fit_wear/core/di/injection.dart';
import 'package:fit_wear/core/observers/app_bloc_observer.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/services/crash_reporter.dart';
import 'package:fit_wear/core/services/current_locale.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/auth/ui/view_models/session_view_model.dart';
import 'package:fit_wear/features/settings/domain/repositories/settings_repository.dart';
import 'package:fit_wear/features/settings/ui/view_models/app_preferences_view_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Shared start-up for every flavor: error handlers, observer, DI, then the app.
Future<void> bootstrap(AppFlavor flavor) async {
  const CrashReporter crashReporter = DebugLogCrashReporter();

  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      unawaited(crashReporter.recordFlutterError(details));
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(crashReporter.recordError(error, stack, fatal: true, context: 'platform'));
      return true;
    };
    if (kReleaseMode) {
      ErrorWidget.builder = (_) => const _FriendlyErrorWidget();
    }
    LicenseRegistry.addLicense(_fontLicenses);

    Bloc.observer = const AppBlocObserver(crashReporter);
    await configureDependencies(
      environment: AppEnvironment.forFlavor(flavor),
      crashReporter: crashReporter,
    );

    final preferences = AppPreferencesViewModel(
      getIt<SettingsRepository>(),
      getIt<CurrentLocale>(),
      deviceLanguageCode: PlatformDispatcher.instance.locale.languageCode,
    );

    final auth = getIt<AuthRepository>();
    runApp(
      FitWearApp(
        router: createAppRouter(auth),
        preferences: preferences,
        session: SessionViewModel(auth),
      ),
    );
  }, (error, stack) => crashReporter.recordError(error, stack, fatal: true, context: 'zone'));
}

/// The bundled fonts are under the SIL Open Font License, which must be shown.
Stream<LicenseEntry> _fontLicenses() async* {
  const families = {
    'Fraunces': 'fraunces',
    'Manrope': 'manrope',
    'Amiri': 'amiri',
    'IBM Plex Sans Arabic': 'ibmplexsansarabic',
  };
  for (final MapEntry(key: family, value: file) in families.entries) {
    final text = await rootBundle.loadString('assets/fonts/licenses/OFL-$file.txt');
    yield LicenseEntryWithLineBreaks([family], text);
  }
}

/// Shown in release builds instead of the red error screen.
class _FriendlyErrorWidget extends StatelessWidget {
  const _FriendlyErrorWidget();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Colors.transparent,
    child: Center(child: Icon(Icons.error_outline_rounded, size: 32)),
  );
}
