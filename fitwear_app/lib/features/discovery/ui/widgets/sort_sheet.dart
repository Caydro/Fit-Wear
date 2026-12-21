import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:material_ui/material_ui.dart';

String sortLabel(AppLocalizations l10n, ItemSort sort) => switch (sort) {
  ItemSort.nearest => l10n.sortNearest,
  ItemSort.newest => l10n.sortNewest,
  ItemSort.priceAsc => l10n.sortPriceAsc,
  ItemSort.priceDesc => l10n.sortPriceDesc,
  ItemSort.popular => l10n.sortPopular,
};

/// Returns the chosen order, or null when dismissed.
Future<ItemSort?> showSortSheet(BuildContext context, ItemSort current) =>
    showModalBottomSheet<ItemSort>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(sheet.l10n.sortBy, style: sheet.textStyles.titleLarge),
                ),
              ),
              for (final sort in ItemSort.values)
                ListTile(
                  title: Text(sortLabel(sheet.l10n, sort)),
                  selected: sort == current,
                  trailing: sort == current ? const Icon(Icons.check_rounded) : null,
                  onTap: () => Navigator.pop(sheet, sort),
                ),
            ],
          ),
        ),
      ),
    );
