import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/router/home_leading.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/core/widgets/user_text.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/ui/view_models/inbox_view_models.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_lists_view_models.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_labels.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// S42 notification centre.
class NotificationsView extends StatelessWidget {
  const NotificationsView({required this.onOpen, super.key});

  final void Function(BuildContext context, AppNotification notification) onOpen;

  static const _loadMoreExtent = 400.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<NotificationsViewModel>();
    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(l10n.notificationsTitle),
        actions: [
          IconButton(
            tooltip: l10n.markAllRead,
            icon: const Icon(Icons.done_all_rounded),
            onPressed: viewModel.markAllRead,
          ),
        ],
      ),
      body: BlocBuilder<NotificationsViewModel, PagedState<AppNotification>>(
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading when state.items.isEmpty => const Center(child: FwLoader()),
          LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.refresh),
          _ when state.isEmpty => EmptyView(
            icon: Icons.notifications_none_rounded,
            title: l10n.notificationsEmptyTitle,
            message: l10n.notificationsEmptyBody,
          ),
          _ => NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < _loadMoreExtent) unawaited(viewModel.loadMore());
              return false;
            },
            child: RefreshIndicator(
              onRefresh: viewModel.refresh,
              child: ListView.separated(
                padding: context.listPadding,
                itemCount: state.items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final n = state.items[index];
                  final at = n.createdAt?.toLocal();
                  return ListTile(
                    tileColor: n.isRead
                        ? null
                        : context.colors.primaryContainer.withValues(alpha: 0.25),
                    leading: Icon(switch (n.type) {
                      'saved_search_match' => Icons.bookmark_outline_rounded,
                      'deal_completed' => Icons.star_outline_rounded,
                      _ => Icons.handshake_outlined,
                    }),
                    title: Text(notificationText(l10n, n)),
                    subtitle: at == null
                        ? null
                        : Text(
                            DateFormat.MMMd(Localizations.localeOf(context).languageCode)
                                .add_jm()
                                .format(at),
                          ),
                    onTap: () {
                      unawaited(viewModel.open(n));
                      onOpen(context, n);
                    },
                  );
                },
              ),
            ),
          ),
        },
      ),
    );
  }
}

/// A member's reviews.
class ReviewsView extends StatelessWidget {
  const ReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<ReviewsViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewsTitle)),
      body: BlocBuilder<ReviewsViewModel, PagedState<Review>>(
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading when state.items.isEmpty => const Center(child: FwLoader()),
          LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.refresh),
          _ when state.isEmpty => EmptyView(
            icon: Icons.star_outline_rounded,
            title: l10n.reviewsEmpty,
          ),
          _ => RefreshIndicator(
            onRefresh: viewModel.refresh,
            child: ListView.separated(
              padding: context.listPadding,
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final review = state.items[index];
                return ListTile(
                  title: Row(
                    children: [
                      for (var i = 1; i <= 5; i++)
                        Icon(
                          i <= review.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: AppSpacing.md,
                          color: context.colors.primary,
                        ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          review.reviewerName ?? l10n.someone,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  subtitle: review.comment == null ? null : UserText(review.comment!),
                );
              },
            ),
          ),
        },
      ),
    );
  }
}
