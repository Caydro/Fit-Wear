import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/widgets/paged_item_grid.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/discovery/ui/view_models/item_feed_view_model.dart';
import 'package:fit_wear/features/discovery/ui/widgets/discovery_item_tile.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S15 saved items. Sold or paused items stay with their status so nothing silently vanishes.
class FavoritesView extends StatelessWidget {
  const FavoritesView({required this.onOpenItem, super.key});

  final void Function(BuildContext context, ItemCard item) onOpenItem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<FavoritesViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.favorites)),
      body: BlocBuilder<FavoritesViewModel, PagedState<ItemCard>>(
        builder: (context, state) => PagedItemGrid<ItemCard>(
          state: state,
          skeleton: const ItemCardSkeleton(),
          empty: EmptyView(
            icon: Icons.favorite_border_rounded,
            title: l10n.favoritesEmptyTitle,
            message: l10n.favoritesEmptyBody,
          ),
          onRefresh: viewModel.refresh,
          onLoadMore: viewModel.loadMore,
          itemBuilder: (context, item) =>
              DiscoveryItemTile(item: item, onTap: () => onOpenItem(context, item)),
        ),
      ),
    );
  }
}
