import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Which sign-in button is working, and what went wrong.
class SignInHubState extends Equatable {
  const SignInHubState({
    required this.availableProviders,
    this.busyProvider,
    this.failure,
    this.result,
  });

  final List<SocialProvider> availableProviders;
  final SocialProvider? busyProvider;
  final Failure? failure;
  final SignInResult? result;

  bool get isBusy => busyProvider != null;

  @override
  List<Object?> get props => [availableProviders, busyProvider, failure, result];
}

/// S07: choose how to sign in. Runs Google and Apple sign-in itself.
@injectable
class SignInHubViewModel extends Cubit<SignInHubState> {
  SignInHubViewModel(this._auth)
    : super(
        SignInHubState(
          availableProviders: [
            for (final provider in SocialProvider.values)
              if (_auth.isSocialAvailable(provider)) provider,
          ],
        ),
      );

  final AuthRepository _auth;

  Future<void> socialSignIn(SocialProvider provider) async {
    if (state.isBusy) return;
    emit(SignInHubState(availableProviders: state.availableProviders, busyProvider: provider));
    final result = await _auth.socialSignIn(provider);
    if (isClosed) return;
    emit(
      SignInHubState(
        availableProviders: state.availableProviders,
        result: result.valueOrNull,
        // Closing the provider's sheet is not an error worth showing.
        failure: result.failureOrNull is CancelledFailure ? null : result.failureOrNull,
      ),
    );
  }
}
