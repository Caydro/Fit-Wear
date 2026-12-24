import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/avatar.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/ui/view_models/inbox_view_models.dart';
import 'package:fit_wear/features/chat/ui/widgets/meeting_place_widgets.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_lists_view_models.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_labels.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The Deals tab: chats and offers in one place.
class InboxView extends StatefulWidget {
  const InboxView({
    required this.isSignedIn,
    required this.createInbox,
    required this.createDeals,
    required this.onOpenChat,
    required this.onOpenDeal,
    required this.onOpenNotifications,
    required this.onSignIn,
    super.key,
    this.chatPane,
  });

  /// The open chat, shown beside the list where there is room for both.
  final Widget Function(String conversationId)? chatPane;

  final bool isSignedIn;
  final InboxViewModel Function() createInbox;
  final DealsListViewModel Function(DealsRoleFilter role, {required bool open}) createDeals;
  final void Function(BuildContext context, Conversation conversation) onOpenChat;
  final void Function(BuildContext context, Deal deal) onOpenDeal;
  final void Function(BuildContext context) onOpenNotifications;
  final void Function(BuildContext context) onSignIn;

  @override
  State<InboxView> createState() => _InboxViewState();
}

class _InboxViewState extends State<InboxView> {
  static const double _listWidth = 360;

  /// Keeps the list (scroll position, tab) when the window grows into two panes.
  final GlobalKey<State<StatefulWidget>> _listKey = GlobalKey();
  String? _openId;

  @override
  Widget build(BuildContext context) {
    final chatPane = widget.chatPane;
    if (!widget.isSignedIn || chatPane == null || !context.isExpanded) {
      return KeyedSubtree(
        key: _listKey,
        child: _list(context, onOpenChat: widget.onOpenChat),
      );
    }
    final openId = _openId;
    return Row(
      children: [
        SizedBox(
          width: _listWidth,
          child: PaneScope(
            child: KeyedSubtree(
              key: _listKey,
              child: _list(
                context,
                openId: openId,
                onOpenChat: (_, conversation) => setState(() => _openId = conversation.id),
              ),
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: PaneScope(
            child: openId == null
                ? Scaffold(
                    body: EmptyView(
                      icon: Icons.forum_outlined,
                      title: context.l10n.inboxPickTitle,
                      message: context.l10n.inboxPickBody,
                    ),
                  )
                : chatPane(openId),
          ),
        ),
      ],
    );
  }

  Widget _list(
    BuildContext context, {
    required void Function(BuildContext context, Conversation conversation) onOpenChat,
    String? openId,
  }) {
    final l10n = context.l10n;
    if (!widget.isSignedIn) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.navInbox)),
        body: StatusView(
          icon: Icons.forum_outlined,
          title: l10n.navInbox,
          message: l10n.inboxSignIn,
          actionLabel: l10n.signIn,
          onAction: () => widget.onSignIn(context),
        ),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navInbox),
          actions: [_Bell(onTap: () => widget.onOpenNotifications(context))],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.inboxMessages),
              Tab(text: l10n.inboxOffers),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            BlocProvider(
              create: (_) {
                final viewModel = widget.createInbox();
                unawaited(viewModel.refresh());
                return viewModel;
              },
              child: _Conversations(onOpen: onOpenChat, openId: openId),
            ),
            _Offers(createDeals: widget.createDeals, onOpen: widget.onOpenDeal),
          ],
        ),
      ),
    );
  }
}

/// Opens the notifications and shows how many are new.
class _Bell extends StatelessWidget {
  const _Bell({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = context.select<BadgesViewModel, int>((b) => b.state.unreadNotifications);
    return IconButton(
      tooltip: context.l10n.notificationsTitle,
      onPressed: onTap,
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text('$unread'),
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

/// The "Messages" half of the inbox.
class _Conversations extends StatelessWidget {
  const _Conversations({required this.onOpen, this.openId});

  /// The chat shown beside the list.
  final String? openId;

  final void Function(BuildContext context, Conversation conversation) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<InboxViewModel>();
    return BlocBuilder<InboxViewModel, PagedState<Conversation>>(
      builder: (context, state) => _PagedList<Conversation>(
        state: state,
        onRefresh: viewModel.refresh,
        onLoadMore: viewModel.loadMore,
        empty: EmptyView(
          icon: Icons.forum_outlined,
          title: l10n.inboxEmptyTitle,
          message: l10n.inboxEmptyBody,
        ),
        itemBuilder: (context, conversation) => _ConversationTile(
          conversation: conversation,
          isOpen: conversation.id == openId,
          onTap: () {
            viewModel.markOpened(conversation.id);
            onOpen(context, conversation);
          },
        ),
      ),
    );
  }
}

/// One chat in the inbox: item, person, last message and unread count.
class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation, required this.onTap, this.isOpen = false});

  final bool isOpen;

  final Conversation conversation;
  final VoidCallback onTap;

  static const double _thumb = 56;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = conversation.lastMessage;
    final preview = switch (last?.type) {
      MessageType.photo => l10n.chatPhoto,
      MessageType.meeting =>
        '${l10n.meetingPlace}: ${meetingPlaceName(l10n, last!.meeting?.place)}',
      MessageType.deal => last!.deal == null ? '' : dealCardTitle(context, last.deal!),
      _ => last?.body ?? '',
    };
    final colors = context.colors;
    final unread = conversation.unreadCount > 0;
    final at = conversation.lastMessageAt?.toLocal();
    final language = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final time = at == null
        ? ''
        : (at.year == now.year && at.month == now.month && at.day == now.day)
        ? DateFormat.jm(language).format(at)
        : DateFormat.MMMd(language).format(at);
    return ListTile(
      selected: isOpen,
      selectedTileColor: colors.secondaryContainer,
      selectedColor: colors.onSecondaryContainer,
      onTap: onTap,
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.input),
            child: SizedBox.square(
              dimension: _thumb,
              child: NetworkPhoto(url: conversation.item.coverUrl, decodeWidth: _thumb),
            ),
          ),
          PositionedDirectional(
            bottom: -AppSpacing.xxs,
            end: -AppSpacing.xxs,
            child: Avatar(
              size: AppSpacing.lg,
              url: conversation.otherParty.avatarUrl,
              name: conversation.otherParty.name,
            ),
          ),
        ],
      ),
      title: Text(
        conversation.otherParty.name ?? l10n.someone,
        style: context.textStyles.titleMedium,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (conversation.item.title != null)
            Text(
              conversation.item.title!,
              style: context.textStyles.labelSmall?.copyWith(color: colors.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          if (preview.isNotEmpty)
            Text(
              preview,
              style: unread
                  ? context.textStyles.titleSmall
                  : context.textStyles.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            time,
            style: context.textStyles.labelSmall?.copyWith(
              color: unread ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
          if (unread) ...[
            const SizedBox(height: AppSpacing.xxs),
            Badge(
              backgroundColor: colors.primary,
              textColor: colors.onPrimary,
              label: Text('${conversation.unreadCount}'),
            ),
          ],
        ],
      ),
    );
  }
}

/// The "Offers" half of the inbox, selling or buying, open or finished.
class _Offers extends StatefulWidget {
  const _Offers({required this.createDeals, required this.onOpen});

  final DealsListViewModel Function(DealsRoleFilter role, {required bool open}) createDeals;
  final void Function(BuildContext context, Deal deal) onOpen;

  @override
  State<_Offers> createState() => _OffersState();
}

class _OffersState extends State<_Offers> {
  DealsRoleFilter _role = DealsRoleFilter.selling;
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<DealsRoleFilter>(
                  segments: [
                    ButtonSegment(value: DealsRoleFilter.selling, label: Text(l10n.dealsSelling)),
                    ButtonSegment(value: DealsRoleFilter.buying, label: Text(l10n.dealsBuying)),
                  ],
                  selected: {_role},
                  onSelectionChanged: (s) => setState(() => _role = s.first),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Row(
            children: [
              ChoiceChip(
                label: Text(l10n.dealsOpen),
                selected: _open,
                onSelected: (_) => setState(() => _open = true),
              ),
              const SizedBox(width: AppSpacing.xs),
              ChoiceChip(
                label: Text(l10n.dealsClosed),
                selected: !_open,
                onSelected: (_) => setState(() => _open = false),
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocProvider(
            key: ValueKey('$_role-$_open'),
            create: (_) {
              final viewModel = widget.createDeals(_role, open: _open);
              unawaited(viewModel.refresh());
              return viewModel;
            },
            child: _DealsList(onOpen: widget.onOpen),
          ),
        ),
      ],
    );
  }
}

/// The deals for the chosen filters.
class _DealsList extends StatelessWidget {
  const _DealsList({required this.onOpen});

  final void Function(BuildContext context, Deal deal) onOpen;

  static const double _thumb = 56;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<DealsListViewModel>();
    return BlocBuilder<DealsListViewModel, PagedState<Deal>>(
      builder: (context, state) => _PagedList<Deal>(
        state: state,
        onRefresh: viewModel.refresh,
        onLoadMore: viewModel.loadMore,
        empty: EmptyView(
          icon: Icons.swap_horiz_rounded,
          title: l10n.dealsEmptyTitle,
          message: l10n.dealsEmptyBody,
        ),
        itemBuilder: (context, deal) {
          final amount = deal.amount == null ? null : money(context, deal.amount!);
          return ListTile(
            onTap: () => onOpen(context, deal),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.input),
              child: SizedBox.square(
                dimension: _thumb,
                child: NetworkPhoto(url: deal.item.coverUrl, decodeWidth: _thumb),
              ),
            ),
            title: Text(
              deal.item.title ?? l10n.untitledItem,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              [
                dealKindLabel(l10n, deal.kind),
                ?amount,
                deal.otherParty.name ?? l10n.someone,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                DealStatusChip(status: deal.status),
                if (deal.isMyTurn) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.dealYourTurn,
                    style: context.textStyles.labelSmall?.copyWith(color: context.colors.primary),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A lazily built list for a [PagedState] with pull to refresh and inline load-more retry.
class _PagedList<T> extends StatelessWidget {
  const _PagedList({
    required this.state,
    required this.onRefresh,
    required this.onLoadMore,
    required this.empty,
    required this.itemBuilder,
  });

  final PagedState<T> state;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLoadMore;
  final Widget empty;
  final Widget Function(BuildContext context, T item) itemBuilder;

  static const _loadMoreExtent = 400.0;

  @override
  Widget build(BuildContext context) {
    return switch (state.status) {
      LoadStatus.loading when state.items.isEmpty => const Center(child: FwLoader()),
      LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: onRefresh),
      _ when state.isEmpty => RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: [empty]),
      ),
      _ => NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < _loadMoreExtent) unawaited(onLoadMore());
          return false;
        },
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.separated(
            padding: context.listPadding,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.items.length + 1,
            separatorBuilder: (_, _) => const Divider(height: 1, indent: AppSpacing.md),
            itemBuilder: (context, index) {
              if (index < state.items.length) return itemBuilder(context, state.items[index]);
              if (state.isLoadingMore) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: FwLoader()),
                );
              }
              if (state.loadMoreFailure != null) {
                return Center(
                  child: AppButton(
                    label: context.l10n.retry,
                    expand: false,
                    variant: AppButtonVariant.text,
                    onPressed: onLoadMore,
                  ),
                );
              }
              return const SizedBox(height: AppSpacing.xl);
            },
          ),
        ),
      ),
    };
  }
}
