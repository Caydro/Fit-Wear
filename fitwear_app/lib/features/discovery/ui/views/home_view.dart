import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/paged_item_grid.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/discovery/domain/repositories/search_area_repository.dart';
import 'package:fit_wear/features/discovery/ui/view_models/item_feed_view_model.dart';
import 'package:fit_wear/features/discovery/ui/widgets/discovery_item_tile.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The three lists on Home.
enum HomeFeed { nearby, newest, forYou }

/// S10 Home: three feeds of live items around the member.
class HomeView extends StatelessWidget {
  const HomeView({
    required this.createFeed,
    required this.onOpenItem,
    required this.onOpenMap,
    required this.onOpenFavorites,
    super.key,
  });

  final ItemFeedViewModel Function(HomeFeed feed) createFeed;
  final void Function(BuildContext context, ItemCard item) onOpenItem;
  final void Function(BuildContext context) onOpenMap;
  final void Function(BuildContext context) onOpenFavorites;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: HomeFeed.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.appName, style: context.textStyles.headlineSmall),
          actions: [
            IconButton(
              tooltip: l10n.mapView,
              icon: const Icon(Icons.map_outlined),
              onPressed: () => onOpenMap(context),
            ),
            IconButton(
              tooltip: l10n.favorites,
              icon: const Icon(Icons.favorite_border_rounded),
              onPressed: () => onOpenFavorites(context),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.feedNearby),
              Tab(text: l10n.feedNew),
              Tab(text: l10n.feedForYou),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final feed in HomeFeed.values)
              _KeepAlive(
                child: BlocProvider(
                  create: (_) {
                    final viewModel = createFeed(feed);
                    unawaited(viewModel.refresh());
                    return viewModel;
                  },
                  child: _FeedTab(showArea: feed == HomeFeed.nearby, onOpenItem: onOpenItem),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One of the lists on Home.
class _FeedTab extends StatelessWidget {
  const _FeedTab({required this.showArea, required this.onOpenItem});

  final bool showArea;
  final void Function(BuildContext context, ItemCard item) onOpenItem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<ItemFeedViewModel>();
    return BlocBuilder<ItemFeedViewModel, PagedState<ItemCard>>(
      builder: (context, state) => PagedItemGrid<ItemCard>(
        state: state,
        header: showArea ? _AreaLine(area: viewModel.area) : null,
        skeleton: const ItemCardSkeleton(),
        empty: EmptyView(title: l10n.feedEmptyTitle, message: l10n.feedEmptyBody),
        onRefresh: viewModel.refresh,
        onLoadMore: viewModel.loadMore,
        itemBuilder: (context, item) =>
            DiscoveryItemTile(item: item, onTap: () => onOpenItem(context, item)),
      ),
    );
  }
}

/// Says around which place "nearby" is.
class _AreaLine extends StatelessWidget {
  const _AreaLine({required this.area});

  final SearchArea area;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (area.source) {
      SearchAreaSource.device => l10n.areaNearYou,
      SearchAreaSource.homeCity => l10n.areaNearCity(area.cityName ?? ''),
      SearchAreaSource.none => l10n.areaEverywhere,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
      child: Row(
        children: [
          Icon(
            Icons.place_outlined,
            size: AppSpacing.md + AppSpacing.xxs,
            color: context.colors.primary,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Text(label, style: context.textStyles.labelLarge),
        ],
      ),
    );
  }
}

/// Keeps a tab's list and scroll position while another tab is open.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
