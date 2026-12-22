import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/l10n/label_helpers.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/core/widgets/section_card.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/listing_labels.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Step 6: everything at a glance, each section with a way back to edit it.
class ReviewStep extends StatelessWidget {
  const ReviewStep({required this.currency, super.key});

  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final state = context.watch<ListingEditorViewModel>().state;
    final viewModel = context.read<ListingEditorViewModel>();
    final draft = state.draft;
    final lookups = state.lookups!;
    final problems = state.problemsFor(EditorStep.review);
    final colors = context.colors;
    String? missing(List<String> fields) =>
        fields.any(problems.containsKey) ? l10n.needsAttention : null;

    Widget row(IconData icon, String title, String? value, EditorStep step, List<String> fields) {
      final problem = missing(fields);
      return SectionTile(
        icon: problem == null ? icon : Icons.error_outline_rounded,
        title: title,
        subtitle: problem ?? ((value?.isEmpty ?? true) ? l10n.notSet : value),
        trailing: const Icon(Icons.edit_outlined),
        onTap: () => viewModel.goTo(step),
      );
    }

    final size = lookups.sizeById(draft.sizeValueId)?.label;
    final price = priceLabel(
      l10n,
      language,
      draft.dealType,
      draft.priceMinor == null ? null : Money(draft.priceMinor!, currency),
    );
    return ListView(
      padding: context.pagePadding(),
      children: [
        SizedBox(
          height: 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final photo in draft.photos.where((p) => p.isUploaded))
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.input),
                    child: SizedBox(
                      width: 96,
                      child: NetworkPhoto(url: photo.remote!.thumbUrl, decodeWidth: 96),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SectionCard(
          children: [
            row(
              Icons.photo_library_outlined,
              l10n.photosTitle,
              l10n.photoCount(state.uploadedPhotoCount),
              EditorStep.photos,
              ['photos'],
            ),
            row(Icons.title_rounded, l10n.itemTitleLabel, draft.title, EditorStep.details, [
              'title',
            ]),
            row(
              Icons.category_outlined,
              l10n.categoryTitle,
              [
                state.type?.name,
                if (draft.audience != null) audienceLabel(l10n, draft.audience!),
              ].whereType<String>().join(' · '),
              EditorStep.details,
              ['category_id', 'audience'],
            ),
            row(
              Icons.auto_awesome_outlined,
              l10n.conditionTitle,
              draft.condition == null ? null : conditionLabel(l10n, draft.condition!),
              EditorStep.details,
              ['condition'],
            ),
            row(Icons.straighten_rounded, l10n.sizeTitle, size, EditorStep.size, ['size_value_id']),
            row(Icons.sell_outlined, l10n.dealTitle, price, EditorStep.deal, [
              'deal_type',
              'price_minor',
            ]),
            row(
              Icons.place_outlined,
              l10n.itemLocationTitle,
              draft.area ?? draft.cityName,
              EditorStep.location,
              ['location', 'delivery', 'shipping_paid_by'],
            ),
          ],
        ),
        if (problems.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Text(
              l10n.finishBeforePublishing,
              style: context.textStyles.bodyMedium?.copyWith(color: colors.error),
            ),
          ),
      ],
    );
  }
}
