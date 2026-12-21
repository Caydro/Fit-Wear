import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/services/connectivity_service.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/features/chat/ui/view_models/inbox_view_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom navigation: Home, Search, [Add item], Inbox, Profile. "Add item" is
/// not a tab; it opens the full-screen listing flow.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, required this.connectivity, super.key});

  final StatefulNavigationShell navigationShell;
  final ConnectivityService connectivity;

  // Destination index 2 is the Add button; tabs map around it.
  static const _addIndex = 2;

  int get _selectedDestination => navigationShell.currentIndex >= _addIndex
      ? navigationShell.currentIndex + 1
      : navigationShell.currentIndex;

  void _onDestinationSelected(BuildContext context, int destination) {
    if (destination == _addIndex) {
      unawaited(HapticFeedback.mediumImpact());
      unawaited(const SellRoute().push<void>(context));
      return;
    }
    final branch = destination > _addIndex ? destination - 1 : destination;
    navigationShell.goBranch(branch, initialLocation: branch == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Scaffold(
      body: _OfflineAware(connectivity: connectivity, child: navigationShell),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedDestination,
        onDestinationSelected: (index) => _onDestinationSelected(context, index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(icon: const Icon(Icons.search_rounded), label: l10n.navSearch),
          NavigationDestination(
            icon: Container(
              width: AppSizes.minTapTarget,
              height: AppSizes.minTapTarget,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
                boxShadow: context.tokens.softShadow,
              ),
              child: Icon(Icons.add_rounded, color: colors.onPrimary),
            ),
            label: l10n.navSell,
          ),
          NavigationDestination(
            icon: BlocSelector<BadgesViewModel, BadgesState, int>(
              selector: (badges) => badges.unreadMessages,
              builder: (context, unread) => Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.forum_outlined),
              ),
            ),
            selectedIcon: const Icon(Icons.forum_rounded),
            label: l10n.navInbox,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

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
