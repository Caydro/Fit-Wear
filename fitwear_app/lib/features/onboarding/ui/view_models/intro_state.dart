import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';

/// How startup is going.
sealed class IntroState extends Equatable {
  const IntroState();

  @override
  List<Object?> get props => [];
}

/// Still restoring the session and loading settings.
final class IntroLoading extends IntroState {
  const IntroLoading();
}

/// Startup finished; the app can open.
final class IntroReady extends IntroState {
  const IntroReady({required this.hasSession, this.needsOnboarding = false});

  final bool hasSession;

  /// First launch: show language, intro pages and location before the app.
  final bool needsOnboarding;

  @override
  List<Object?> get props => [hasSession, needsOnboarding];
}

/// This version is too old; [storeUrl] leads to the new one.
final class IntroForceUpdate extends IntroState {
  const IntroForceUpdate({this.storeUrl});

  final String? storeUrl;

  @override
  List<Object?> get props => [storeUrl];
}

/// The service is down for maintenance.
final class IntroMaintenance extends IntroState {
  const IntroMaintenance();
}

/// No fresh config and no usable cache: show an error with retry.
final class IntroFailed extends IntroState {
  const IntroFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
