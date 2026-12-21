import 'dart:async';
import 'dart:developer' as developer;

import 'package:fit_wear/core/services/crash_reporter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One observer for every ViewModel: logs lifecycle in debug builds and
/// forwards errors to the crash reporter in all builds.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver(this._crashReporter);

  final CrashReporter _crashReporter;

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    _log('create', bloc);
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    _log('change', bloc, '${change.currentState.runtimeType} -> ${change.nextState.runtimeType}');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    unawaited(
      _crashReporter.recordError(error, stackTrace, context: 'viewmodel:${bloc.runtimeType}'),
    );
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    _log('close', bloc);
  }

  // Only runtime types are logged, never state contents (they may hold personal data).
  void _log(String event, BlocBase<dynamic> bloc, [String detail = '']) {
    if (kDebugMode) developer.log(detail, name: 'VM:$event:${bloc.runtimeType}');
  }
}
