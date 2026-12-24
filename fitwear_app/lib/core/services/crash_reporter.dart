import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Where uncaught errors go. The Firebase Crashlytics implementation is added
/// when the Firebase projects exist; until then errors go to the debug log.
/// Never pass tokens or personal data in `context`.
abstract interface class CrashReporter {
  Future<void> recordError(Object error, StackTrace? stack, {bool fatal = false, String? context});
  Future<void> recordFlutterError(FlutterErrorDetails details);
}

/// Prints crashes while developing. Replace it with a real service before release.
class DebugLogCrashReporter implements CrashReporter {
  const DebugLogCrashReporter();

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? context,
  }) async {
    developer.log(
      '${fatal ? 'FATAL ' : ''}${context ?? 'error'}: $error',
      name: 'CrashReporter',
      error: error,
      stackTrace: stack,
    );
  }

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) =>
      recordError(details.exception, details.stack, fatal: true, context: 'flutter');
}
