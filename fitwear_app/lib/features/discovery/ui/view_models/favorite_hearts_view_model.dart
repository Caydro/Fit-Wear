import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Counts changes so hearts redraw; which items are saved lives in the repository.
class FavoriteHeartsState extends Equatable {
  const FavoriteHeartsState({this.version = 0});

  /// Bumped on every change so hearts rebuild; the ids live in the repository.
  final int version;

  @override
  List<Object?> get props => [version];
}

/// What came of tapping a heart.
sealed class FavoriteToggleOutcome {
  const FavoriteToggleOutcome();
}

/// The heart changed.
final class FavoriteToggled extends FavoriteToggleOutcome {
  const FavoriteToggled({required this.isFavorite});
  final bool isFavorite;
}

/// A guest tapped it: invite them to sign in.
final class FavoriteNeedsSignIn extends FavoriteToggleOutcome {
  const FavoriteNeedsSignIn();
}

/// It could not be saved, so the heart went back.
final class FavoriteFailed extends FavoriteToggleOutcome {
  const FavoriteFailed(this.failure);
  final Failure failure;
}

/// App-wide hearts. One instance for the whole app so every card agrees.
@lazySingleton
class FavoriteHeartsViewModel extends Cubit<FavoriteHeartsState> {
  FavoriteHeartsViewModel(this._favorites, this._auth) : super(const FavoriteHeartsState()) {
    _subscription = _favorites.changes.listen(
      (_) => emit(FavoriteHeartsState(version: state.version + 1)),
    );
  }

  final FavoritesRepository _favorites;
  final AuthRepository _auth;
  late final StreamSubscription<Set<String>> _subscription;

  bool isFavorite(String itemId, {bool? serverValue}) =>
      _favorites.isFavorite(itemId, serverValue: serverValue);

  /// Flips at once; the heart springs back if the server says no.
  Future<FavoriteToggleOutcome> toggle(String itemId, {bool? serverValue}) async {
    if (_auth.currentUser == null) return const FavoriteNeedsSignIn();
    final result = await _favorites.toggle(
      itemId,
      currentlyFavorite: isFavorite(itemId, serverValue: serverValue),
    );
    return switch (result) {
      Ok(:final value) => FavoriteToggled(isFavorite: value),
      Err(:final failure) => FavoriteFailed(failure),
    };
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
