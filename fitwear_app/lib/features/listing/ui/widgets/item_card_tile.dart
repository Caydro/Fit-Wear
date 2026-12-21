import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/core/widgets/skeleton.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/listing_labels.dart';
import 'package:material_ui/material_ui.dart';

String itemHeroTag(String itemId) => 'item-photo-$itemId';

/// Grid card: 4:5 cover, price or "Exchange" badge, size chip, area.
class ItemCardTile extends StatelessWidget {
  const ItemCardTile({required this.item, required this.onTap, super.key, this.showStatus = false});

  final ItemCard item;
  final VoidCallback onTap;

  /// "My listings" shows the status instead of hiding non-live items.
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final language = Localizations.localeOf(context).languageCode;
    final price = priceLabel(l10n, language, item.dealType, item.price);
    final place = item.area ?? item.city;
    return Semantics(
      button: true,
      label: [
        item.title,
        price,
        item.sizeLabel,
        place,
      ].whereType<String>().where((s) => s.isNotEmpty).join(', '),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 4 / 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.card),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: itemHeroTag(item.id),
                        child: LayoutBuilder(
                          builder: (context, c) =>
                              NetworkPhoto(url: item.coverUrl, decodeWidth: c.maxWidth),
                        ),
                      ),
                      if (item.sizeLabel != null)
                        PositionedDirectional(
                          top: AppSpacing.xs,
                          start: AppSpacing.xs,
                          child: _Pill(
                            text: item.sizeLabel!,
                            background: colors.surface.withValues(alpha: 0.9),
                          ),
                        ),
                      if (showStatus)
                        PositionedDirectional(
                          top: AppSpacing.xs,
                          end: AppSpacing.xs,
                          child: _Pill(
                            text: statusLabel(l10n, item.status),
                            background: colors.secondaryContainer,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              if (price.isNotEmpty)
                Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: item.dealType == DealType.exchange ? colors.primary : colors.onSurface,
                  ),
                ),
              Text(
                item.title ?? l10n.untitledItem,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodySmall,
              ),
              if (place != null)
                Text(
                  place,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.background});

  final String text;
  final Color background;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppRadii.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
      child: Text(text, style: context.textStyles.labelSmall),
    ),
  );
}

/// Shimmer placeholder in the shape of [ItemCardTile].
class ItemCardSkeleton extends StatelessWidget {
  const ItemCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AspectRatio(
        aspectRatio: 4 / 5,
        child: SkeletonBox(radius: AppRadii.card),
      ),
      SizedBox(height: AppSpacing.xs),
      SkeletonBox(width: 64, height: 14),
      SizedBox(height: AppSpacing.xxs),
      SkeletonBox(width: 110, height: 12),
    ],
  );
}
