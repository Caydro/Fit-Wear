import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/onboarding/domain/models/app_config.dart';

abstract interface class AppConfigRepository {
  /// Fetches fresh config; falls back to a recent cached copy when offline.
  Future<Result<AppConfig>> load();

  /// The last loaded config, if any.
  AppConfig? get current;
}
