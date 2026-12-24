import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/router/home_leading.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/avatar.dart';
import 'package:fit_wear/core/widgets/paged_item_grid.dart';
import 'package:fit_wear/core/widgets/skeleton.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/core/widgets/user_text.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/view_models/my_listings_view_model.dart';
import 'package:fit_wear/features/listing/ui/view_models/seller_profile_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S24: another member's profile and their live listings.
class SellerProfileView extends StatelessWidget {
  const SellerProfileView({required this.onOpenItem, super.key, this.onOpenReviews, this.onReport});

  /// Report this member.
  final void Function(BuildContext context)? onReport;

  final void Function(BuildContext context, ItemCard item) onOpenItem;

  /// Opens the member's reviews; shown once they have any.
  final void Function(BuildContext context)? onOpenReviews;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = context.watch<SellerProfileViewModel>().state;
    final items = context.read<SellerItemsViewModel>();
    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(profile.seller?.name ?? ''),
        actions: [
          if (onReport != null)
            IconButton(
              tooltip: context.l10n.report,
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => onReport!(context),
            ),
        ],
      ),
      body: BlocBuilder<SellerItemsViewModel, PagedState<ItemCard>>(
        builder: (context, state) => PagedItemGrid<ItemCard>(
          state: state,
          onRefresh: () async {
            await Future.wait([context.read<SellerProfileViewModel>().load(), items.refresh()]);
          },
          onLoadMore: items.loadMore,
          skeleton: const ItemCardSkeleton(),
          header: switch (profile.status) {
            LoadStatus.loading => const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Skeleton(child: SkeletonBox(height: 96, radius: AppRadii.card)),
            ),
            LoadStatus.failure => SizedBox(
              height: 280,
              child: ErrorView(
                failure: profile.failure!,
                onRetry: context.read<SellerProfileViewModel>().load,
              ),
            ),
            LoadStatus.ready => _Header(
              seller: profile.seller!,
              onOpenReviews: onOpenReviews == null ? null : () => onOpenReviews!(context),
            ),
          },
          itemBuilder: (context, item) =>
              ItemCardTile(item: item, onTap: () => onOpenItem(context, item)),
          empty: EmptyView(title: l10n.sellerNoItems),
        ),
      ),
    );
  }
}

/// Photo, name, numbers and a few words about the member.
class _Header extends StatelessWidget {
  const _Header({required this.seller, this.onOpenReviews});

  final VoidCallback? onOpenReviews;

  final SellerSummary seller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = context.textStyles;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(size: 80, url: seller.avatarUrl, name: seller.name),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(seller.name ?? l10n.unnamedMember, style: text.headlineSmall),
                    if (seller.city != null)
                      Text(
                        seller.city!,
                        style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    if (seller.isPhoneVerified)
                      Row(
                        children: [
                          Icon(Icons.verified_rounded, size: 16, color: context.tokens.success),
                          const SizedBox(width: AppSpacing.xxs),
                          Text(
                            l10n.phoneVerifiedBadge,
                            style: text.labelMedium?.copyWith(color: context.tokens.success),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              _Fact(
                value: seller.ratingCount == 0 ? '-' : seller.ratingAvg.toStringAsFixed(1),
                label: l10n.ratingsCount(seller.ratingCount),
              ),
              _Fact(value: '${seller.completedDeals}', label: l10n.completedDeals),
              if (seller.activeItemsCount != null)
                _Fact(value: '${seller.activeItemsCount}', label: l10n.liveListings),
              if (seller.memberSince != null)
                _Fact(value: '${seller.memberSince!.year}', label: l10n.memberSince),
            ],
          ),
          if (seller.ratingCount > 0 && onOpenReviews != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(onPressed: onOpenReviews, child: Text(l10n.seeReviews)),
            ),
          if (seller.bio != null) ...[
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Breakpoints.contentWidth),
              child: UserText(seller.bio!, style: text.bodyMedium),
            ),
          ],
        ],
      ),
    );
  }
}

/// A number with what it counts.
class _Fact extends StatelessWidget {
  const _Fact({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: context.textStyles.titleLarge),
      Text(
        label,
        style: context.textStyles.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
      ),
    ],
  );
}
