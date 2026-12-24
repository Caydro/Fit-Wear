import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/services/connectivity_service.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/features/chat/ui/view_models/inbox_view_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Main navigation: Home, Search, [Add item], Inbox, Profile. A bottom bar on phones, a side
/// rail on tablets and phones held sideways. "Add item" is not a tab; it opens the full-screen
/// listing flow.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, required this.connectivity, super.key});

  final StatefulNavigationShell navigationShell;
  final ConnectivityService connectivity;

  void _openTab(int branch) =>
      navigationShell.goBranch(branch, initialLocation: branch == navigationShell.currentIndex);

  static void _addItem(BuildContext context) {
    unawaited(HapticFeedback.mediumImpact());
    unawaited(const SellRoute().push<void>(context));
  }

  @override
  Widget build(BuildContext context) {
    final hasRail = context.isMediumUp;
    final index = navigationShell.currentIndex;
    return Scaffold(
      body: Row(
        children: [
          if (hasRail) _Rail(index: index, onTab: _openTab, onAdd: () => _addItem(context)),
          // Keyed, so turning the device keeps the open page and its state.
          Expanded(
            key: const ValueKey('content'),
            child: MediaQuery.removePadding(
              context: context,
              // The rail already keeps clear of a cut-out on its own side.
              removeLeft: hasRail && Directionality.of(context) == TextDirection.ltr,
              removeRight: hasRail && Directionality.of(context) == TextDirection.rtl,
              child: PaneScope(
                child: _OfflineAware(connectivity: connectivity, child: navigationShell),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: hasRail
          ? null
          : _BottomBar(index: index, onTab: _openTab, onAdd: () => _addItem(context)),
    );
  }
}

/// What a main tab shows in the bar or the rail.
typedef _Tab = ({Widget icon, Widget selectedIcon, String label});

/// In the order of the router's branches.
List<_Tab> _tabs(AppLocalizations l10n) => [
  (
    icon: const Icon(Icons.home_outlined),
    selectedIcon: const Icon(Icons.home_rounded),
    label: l10n.navHome,
  ),
  (
    icon: const Icon(Icons.search_rounded),
    selectedIcon: const Icon(Icons.search_rounded),
    label: l10n.navSearch,
  ),
  (
    icon: const _UnreadBadge(child: Icon(Icons.forum_outlined)),
    selectedIcon: const _UnreadBadge(child: Icon(Icons.forum_rounded)),
    label: l10n.navInbox,
  ),
  (
    icon: const Icon(Icons.person_outline_rounded),
    selectedIcon: const Icon(Icons.person_rounded),
    label: l10n.navProfile,
  ),
];

/// The navigation on phones held upright.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onTab, required this.onAdd});

  final int index;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;

  // Destination index 2 is the Add button; tabs map around it.
  static const _addIndex = 2;

  /// The size of Material's own selection pill, so the label lines up with the others.
  static const double _addWidth = 64;
  static const double _addHeight = 32;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final destinations = [
      for (final tab in _tabs(l10n))
        NavigationDestination(icon: tab.icon, selectedIcon: tab.selectedIcon, label: tab.label),
    ];
    return NavigationBar(
      selectedIndex: index >= _addIndex ? index + 1 : index,
      onDestinationSelected: (destination) => destination == _addIndex
          ? onAdd()
          : onTab(destination > _addIndex ? destination - 1 : destination),
      destinations: [
        ...destinations.take(_addIndex),
        NavigationDestination(
          icon: Container(
            width: _addWidth,
            height: _addHeight,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Icon(Icons.add_rounded, color: colors.onPrimary),
          ),
          label: l10n.navSell,
        ),
        ...destinations.skip(_addIndex),
      ],
    );
  }
}

/// The navigation at the side on tablets and phones held sideways.
class _Rail extends StatelessWidget {
  const _Rail({required this.index, required this.onTab, required this.onAdd});

  final int index;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return LayoutBuilder(
      // Scrolls when a sideways phone is too short for every destination.
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: NavigationRail(
              backgroundColor: colors.surfaceContainerLowest,
              indicatorColor: colors.primaryContainer,
              labelType: NavigationRailLabelType.all,
              selectedLabelTextStyle: context.textStyles.labelMedium,
              unselectedLabelTextStyle: context.textStyles.labelMedium,
              selectedIndex: index,
              onDestinationSelected: onTab,
              leading: IconButton.filled(
                tooltip: l10n.navSell,
                constraints: const BoxConstraints.tightFor(
                  width: AppSizes.minTapTarget,
                  height: AppSizes.minTapTarget,
                ),
                icon: const Icon(Icons.add_rounded),
                onPressed: onAdd,
              ),
              destinations: [
                for (final tab in _tabs(l10n))
                  NavigationRailDestination(
                    icon: tab.icon,
                    selectedIcon: tab.selectedIcon,
                    label: Text(tab.label),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The number of unread messages on the Inbox icon.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocSelector<BadgesViewModel, BadgesState, int>(
    selector: (badges) => badges.unreadMessages,
    builder: (context, unread) =>
        Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: child),
  );
}

/// Shows a strip above the page while the phone has no connection.
class _OfflineAware extends StatelessWidget {
  const _OfflineAware({required this.connectivity, required this.child});

  final ConnectivityService connectivity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: connectivity.onNetworkChanged,
      initialData: connectivity.hasNetwork,
      builder: (context, snapshot) => Column(
        children: [
          AnimatedSize(
            duration: AppMotion.medium,
            child: snapshot.data == false
                ? _OfflineStrip(message: context.l10n.offlineBanner)
                : const SizedBox(width: double.infinity),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// The "no connection" strip.
class _OfflineStrip extends StatelessWidget {
  const _OfflineStrip({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: colors.secondaryContainer,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            child: Row(
              children: [
                Icon(Icons.wifi_off_rounded, size: 18, color: colors.onSecondaryContainer),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    message,
                    style: context.textStyles.labelMedium?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
