import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Unknown until startup has checked, then signed in or out.
enum SessionStatus { unknown, signedOut, signedIn }

/// Who is signed in.
class SessionState extends Equatable {
  const SessionState({required this.status, this.user});

  const SessionState.unknown() : this(status: SessionStatus.unknown);

  final SessionStatus status;
  final AppUser? user;

  bool get isSignedIn => status == SessionStatus.signedIn;

  @override
  List<Object?> get props => [status, user];
}

/// App-wide: who is signed in. Mirrors [AuthRepository.userChanges]; the router
/// listens to it to protect member-only screens.
class SessionViewModel extends Cubit<SessionState> {
  SessionViewModel(this._repository) : super(_from(_repository.currentUser, unknown: true)) {
    _subscription = _repository.userChanges.listen((user) => emit(_from(user)));
  }

  final AuthRepository _repository;
  late final StreamSubscription<AppUser?> _subscription;

  static SessionState _from(AppUser? user, {bool unknown = false}) {
    if (user != null) return SessionState(status: SessionStatus.signedIn, user: user);
    return unknown
        ? const SessionState.unknown()
        : const SessionState(status: SessionStatus.signedOut);
  }

  Future<void> signOut() => _repository.signOut();

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
