import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/widgets/paged_item_grid.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:fit_wear/features/listing/ui/view_models/my_listings_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S25: the member's listings in four tabs.
class MyListingsView extends StatelessWidget {
  const MyListingsView({
    required this.createViewModel,
    required this.onOpen,
    required this.onAdd,
    super.key,
  });

  final MyListingsViewModel Function(MyItemsTab tab) createViewModel;
  final void Function(BuildContext context, ItemCard item) onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = {
      MyItemsTab.active: l10n.tabLive,
      MyItemsTab.draft: l10n.tabDrafts,
      MyItemsTab.paused: l10n.tabPaused,
      MyItemsTab.closed: l10n.tabClosed,
    };
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.myListings),
          bottom: TabBar(
            isScrollable: true,
            tabs: [for (final label in tabs.values) Tab(text: label)],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.navSell),
        ),
        body: TabBarView(
          children: [
            for (final tab in tabs.keys)
              BlocProvider(
                create: (_) {
                  final viewModel = createViewModel(tab);
                  unawaited(viewModel.refresh());
                  return viewModel;
                },
                child: _TabBody(tab: tab, onOpen: onOpen, onAdd: onAdd),
              ),
          ],
        ),
      ),
    );
  }
}

/// The items of one group.
class _TabBody extends StatelessWidget {
  const _TabBody({required this.tab, required this.onOpen, required this.onAdd});

  final MyItemsTab tab;
  final void Function(BuildContext context, ItemCard item) onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<MyListingsViewModel>();
    return BlocBuilder<MyListingsViewModel, PagedState<ItemCard>>(
      builder: (context, state) => PagedItemGrid<ItemCard>(
        state: state,
        onRefresh: viewModel.refresh,
        onLoadMore: viewModel.loadMore,
        skeleton: const ItemCardSkeleton(),
        itemBuilder: (context, item) => ItemCardTile(
          item: item,
          showStatus: tab != MyItemsTab.active,
          onTap: () => onOpen(context, item),
        ),
        empty: EmptyView(
          title: switch (tab) {
            MyItemsTab.active => l10n.noLiveListings,
            MyItemsTab.draft => l10n.noDrafts,
            MyItemsTab.paused => l10n.noPausedListings,
            MyItemsTab.closed => l10n.noClosedListings,
          },
          message: tab == MyItemsTab.active ? l10n.noLiveListingsBody : null,
          actionLabel: tab == MyItemsTab.active ? l10n.navSell : null,
          onAction: tab == MyItemsTab.active ? onAdd : null,
        ),
      ),
    );
  }
}
