import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/skeleton.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// Two-column (wider screens: more) lazy grid for a [PagedState]: skeletons,
/// empty, error, pull to refresh, and "load more" near the end with an inline retry.
class PagedItemGrid<T> extends StatelessWidget {
  const PagedItemGrid({
    required this.state,
    required this.itemBuilder,
    required this.skeleton,
    required this.empty,
    required this.onRefresh,
    required this.onLoadMore,
    super.key,
    this.header,
  });

  final PagedState<T> state;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget skeleton;
  final Widget empty;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLoadMore;
  final Widget? header;

  static const _loadMoreExtent = 600.0;
  static const _minTileWidth = 160.0;
  static const _minTileWidthWide = 200.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            (constraints.maxWidth /
                    (constraints.maxWidth >= Breakpoints.medium
                        ? _minTileWidthWide
                        : _minTileWidth))
                .floor()
                .clamp(2, 6);
        final grid = SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.sm,
          childAspectRatio: 0.62,
        );
        const padding = EdgeInsets.all(AppSpacing.md);
        final slivers = <Widget>[
          if (header != null) SliverToBoxAdapter(child: header),
          switch (state.status) {
            LoadStatus.loading => SliverPadding(
              padding: padding,
              sliver: SliverGrid(
                gridDelegate: grid,
                delegate: SliverChildBuilderDelegate(
                  (_, _) => Skeleton(child: skeleton),
                  childCount: columns * 3,
                ),
              ),
            ),
            LoadStatus.failure => SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(failure: state.failure!, onRetry: onRefresh),
            ),
            LoadStatus.ready when state.items.isEmpty => SliverFillRemaining(
              hasScrollBody: false,
              child: empty,
            ),
            LoadStatus.ready => SliverPadding(
              padding: padding,
              sliver: SliverGrid(
                gridDelegate: grid,
                delegate: SliverChildBuilderDelegate(
                  (context, index) => itemBuilder(context, state.items[index]),
                  childCount: state.items.length,
                ),
              ),
            ),
          },
          if (state.status == LoadStatus.ready && state.items.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: Center(
                  child: state.isLoadingMore
                      ? const FwLoader()
                      : state.loadMoreFailure != null
                      ? AppButton(
                          label: l10n.retry,
                          expand: false,
                          variant: AppButtonVariant.text,
                          onPressed: onLoadMore,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
        ];
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < _loadMoreExtent) unawaited(onLoadMore());
            return false;
          },
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: slivers,
            ),
          ),
        );
      },
    );
  }
}
