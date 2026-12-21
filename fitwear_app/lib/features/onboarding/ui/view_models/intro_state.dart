import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';

sealed class IntroState extends Equatable {
  const IntroState();

  @override
  List<Object?> get props => [];
}

final class IntroLoading extends IntroState {
  const IntroLoading();
}

/// Startup finished; the app can open.
final class IntroReady extends IntroState {
  const IntroReady({required this.hasSession});

  final bool hasSession;

  @override
  List<Object?> get props => [hasSession];
}

final class IntroForceUpdate extends IntroState {
  const IntroForceUpdate({this.storeUrl});

  final String? storeUrl;

  @override
  List<Object?> get props => [storeUrl];
}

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
