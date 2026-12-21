import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/skeleton.dart';
import 'package:fit_wear/features/discovery/ui/view_models/similar_items_view_model.dart';
import 'package:fit_wear/features/discovery/ui/widgets/discovery_item_tile.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal strip of similar items under an item. Hidden when there are none.
class SimilarItemsSection extends StatelessWidget {
  const SimilarItemsSection({required this.onOpenItem, super.key});

  final void Function(BuildContext context, ItemCard item) onOpenItem;

  static const double _tileWidth = 150;
  static const double _stripHeight = 290;
  static const _skeletonCount = 3;

  @override
  Widget build(BuildContext context) => BlocBuilder<SimilarItemsViewModel, SimilarItemsState>(
    builder: (context, state) {
      if (state.status == LoadStatus.failure ||
          (state.status == LoadStatus.ready && state.items.isEmpty)) {
        return const SizedBox.shrink();
      }
      final loading = state.status == LoadStatus.loading;
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Semantics(
                header: true,
                child: Text(context.l10n.similarItems, style: context.textStyles.titleMedium),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: _stripHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: loading ? _skeletonCount : state.items.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) => SizedBox(
                  width: _tileWidth,
                  child: loading
                      ? const Skeleton(child: ItemCardSkeleton())
                      : DiscoveryItemTile(
                          item: state.items[index],
                          onTap: () => onOpenItem(context, state.items[index]),
                        ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
