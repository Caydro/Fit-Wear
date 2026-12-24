import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';

export 'package:fit_wear/core/l10n/generated/app_localizations.dart';

/// Shorthand for the translated texts: `context.l10n.save`.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Turns a failure into a sentence for the member, in their language.
extension FailureMessageX on Failure {
  /// A friendly, localized message. Server messages (already localized by the
  /// API) win for validation, auth and rate-limit answers.
  String localizedMessage(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.errorNetwork,
    TimeoutFailure() => l10n.errorTimeout,
    ServerFailure() => l10n.errorServer,
    UnauthorizedFailure() => l10n.errorUnauthorized,
    ForbiddenFailure(:final message) => message ?? l10n.errorForbidden,
    NotFoundFailure() => l10n.errorNotFound,
    ConflictFailure() => l10n.errorConflict,
    ValidationFailure(:final message) => message ?? l10n.errorValidation,
    RateLimitedFailure(:final retryAfter) =>
      retryAfter == null ? l10n.errorRateLimitedShort : l10n.errorRateLimited(retryAfter.inSeconds),
    CircuitOpenFailure() => l10n.errorServiceUnavailable,
    CancelledFailure() => l10n.errorUnknown,
    CacheFailure() => l10n.errorCache,
    UnknownFailure() => l10n.errorUnknown,
  };
}
