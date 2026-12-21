import 'package:fit_wear/core/config/app_flavor.dart';
import 'package:fit_wear/core/di/injection.config.dart';
import 'package:fit_wear/core/services/crash_reporter.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final GetIt getIt = GetIt.instance;

// AppEnvironment and CrashReporter are registered by hand before init (see below).
@InjectableInit(ignoreUnregisteredTypes: [AppEnvironment, CrashReporter])
Future<void> configureDependencies({
  required AppEnvironment environment,
  required CrashReporter crashReporter,
}) async {
  getIt
    ..registerSingleton<AppEnvironment>(environment)
    ..registerSingleton<CrashReporter>(crashReporter);
  await getIt.init();
}
