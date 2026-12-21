import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/services/app_info_service.dart';
import 'package:fit_wear/core/utils/app_version.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/app_config_repository.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/intro_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Startup work behind the intro animation: restore the member, load the
/// server config and check the minimum supported app version, all in parallel.
@injectable
class IntroViewModel extends Cubit<IntroState> {
  IntroViewModel(this._configRepository, this._auth, this._onboarding, this._appInfo)
    : super(const IntroLoading());

  final AppConfigRepository _configRepository;
  final AuthRepository _auth;
  final OnboardingRepository _onboarding;
  final AppInfoService _appInfo;

  bool _running = false;

  Future<void> start() async {
    if (_running) return;
    _running = true;
    if (state is! IntroLoading) emit(const IntroLoading());

    final (configResult, session, version) = await (
      _configRepository.load(),
      _auth.restoreSession(),
      _appInfo.version(),
    ).wait;
    _running = false;
    if (isClosed) return;

    switch (configResult) {
      case Err(:final failure):
        emit(IntroFailed(failure));
      case Ok(value: final config):
        final platform = _appInfo.platformKey;
        final minimum = config.minimumVersions[platform];
        if (minimum != null && compareVersions(version, minimum) < 0) {
          emit(IntroForceUpdate(storeUrl: config.storeUrls[platform]));
        } else if (config.maintenance) {
          emit(const IntroMaintenance());
        } else {
          emit(
            IntroReady(
              hasSession: session.valueOrNull != null,
              needsOnboarding: !_onboarding.isCompleted,
            ),
          );
        }
    }
  }
}
