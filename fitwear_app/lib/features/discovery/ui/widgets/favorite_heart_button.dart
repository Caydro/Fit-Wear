import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/features/discovery/ui/view_models/favorite_hearts_view_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The heart on cards and item pages. Reads and flips the app-wide favourites.
class FavoriteHeartButton extends StatelessWidget {
  const FavoriteHeartButton({
    required this.itemId,
    super.key,
    this.serverValue,
    this.onCard = false,
  });

  final String itemId;

  /// What the server last said for this item (null for guests).
  final bool? serverValue;

  /// On a photo: a small round chip so the icon reads on any image.
  final bool onCard;

  static const double _cardIconSize = 20;

  Future<void> _toggle(BuildContext context) async {
    unawaited(HapticFeedback.selectionClick());
    final viewModel = context.read<FavoriteHeartsViewModel>();
    final outcome = await viewModel.toggle(itemId, serverValue: serverValue);
    if (!context.mounted) return;
    switch (outcome) {
      case FavoriteNeedsSignIn():
        await const SignInRoute().push<void>(context);
      case FavoriteFailed(:final failure):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.localizedMessage(context.l10n))));
      case FavoriteToggled():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FavoriteHeartsViewModel>();
    final isFavorite = context.read<FavoriteHeartsViewModel>().isFavorite(
      itemId,
      serverValue: serverValue,
    );
    final colors = context.colors;
    final l10n = context.l10n;
    final icon = AnimatedSwitcher(
      duration: AppMotion.fast,
      transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
      child: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        key: ValueKey(isFavorite),
        color: isFavorite ? colors.primary : (onCard ? colors.onSurface : null),
        size: onCard ? _cardIconSize : null,
      ),
    );
    final tooltip = isFavorite ? l10n.removeFavorite : l10n.addFavorite;
    if (!onCard) {
      return IconButton(tooltip: tooltip, onPressed: () => _toggle(context), icon: icon);
    }
    return Semantics(
      button: true,
      toggled: isFavorite,
      label: tooltip,
      child: Material(
        color: colors.surface.withValues(alpha: 0.9),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _toggle(context),
          child: SizedBox.square(
            dimension: AppSizes.minTapTarget,
            child: Center(child: icon),
          ),
        ),
      ),
    );
  }
}
