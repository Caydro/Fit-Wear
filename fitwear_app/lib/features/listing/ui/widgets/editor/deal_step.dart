import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/money_format.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_text_field.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/editor_common.dart';
import 'package:fit_wear/features/listing/ui/widgets/listing_labels.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Step 4: exchange, sell, both or give away; price with "you will receive";
/// what you'd like in exchange.
class DealStep extends StatelessWidget {
  const DealStep({required this.currency, super.key});

  final String currency;

  static const Map<DealType, IconData> _icons = {
    DealType.exchange: Icons.swap_horiz_rounded,
    DealType.sell: Icons.sell_outlined,
    DealType.exchangeOrSell: Icons.compare_arrows_rounded,
    DealType.giveAway: Icons.volunteer_activism_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final state = context.watch<ListingEditorViewModel>().state;
    final viewModel = context.read<ListingEditorViewModel>();
    final draft = state.draft;
    final type = draft.dealType;
    String? error(String field) => editorFieldError(l10n, state, EditorStep.deal, field);

    return ListView(
      padding: context.pagePadding(),
      children: [
        EditorSection(
          title: l10n.dealTitle,
          error: error('deal_type'),
          child: Column(
            children: [
              for (final option in DealType.values)
                ChoiceCard(
                  icon: _icons[option],
                  title: dealTypeLabel(l10n, option),
                  subtitle: dealTypeHelp(l10n, option),
                  selected: type == option,
                  onTap: () => viewModel.update((d) => d.copyWith(dealType: option)),
                ),
            ],
          ),
        ),
        if (type?.needsPrice ?? false) ...[
          AppTextField(
            label: l10n.priceLabel(currency),
            initialValue: draft.priceMinor == null
                ? ''
                : (draft.priceMinor! / 100).toStringAsFixed(draft.priceMinor! % 100 == 0 ? 0 : 2),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            prefixIcon: Icons.payments_outlined,
            onChanged: (value) {
              final minor = parseMoneyInput(value);
              viewModel.update(
                (d) => minor == null ? d.copyWith(clearPrice: true) : d.copyWith(priceMinor: minor),
              );
            },
            errorText: error('price_minor'),
          ),
          if (state.feePreview != null && draft.priceMinor != null)
            _FeeCard(preview: state.feePreview!, language: language),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.negotiable),
            value: draft.negotiable,
            onChanged: (v) => viewModel.update((d) => d.copyWith(negotiable: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.allowCashMeetup),
            subtitle: Text(l10n.allowCashMeetupHelp),
            value: draft.allowCashMeetup,
            onChanged: (v) => viewModel.update((d) => d.copyWith(allowCashMeetup: v)),
          ),
        ],
        if (type?.acceptsExchange ?? false) ...[
          const SizedBox(height: AppSpacing.md),
          EditorSection(
            title: l10n.lookingForTitle,
            hint: l10n.optional,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: l10n.lookingForLabel,
                  hint: l10n.lookingForHint,
                  initialValue: draft.wantedText,
                  maxLength: 300,
                  maxLines: 3,
                  onChanged: (v) => viewModel.update((d) => d.copyWith(wantedText: v)),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final parent in state.lookups!.categories)
                      FilterChip(
                        label: Text(parent.name),
                        selected: draft.wantedCategoryIds.contains(parent.id),
                        onSelected: (on) => viewModel.update((d) {
                          final ids = [...d.wantedCategoryIds];
                          if (!on) {
                            ids.remove(parent.id);
                          } else if (ids.length < 5) {
                            ids.add(parent.id);
                          }
                          return d.copyWith(wantedCategoryIds: ids);
                        }),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// What the seller gets if the item sells at this price.
class _FeeCard extends StatelessWidget {
  const _FeeCard({required this.preview, required this.language});

  final FeePreview preview;
  final String language;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String money(int minor) => formatMoney(minor, preview.currency, language);
    return Card(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      color: context.colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.youWillReceive(money(preview.sellerReceivesMinor)),
              style: context.textStyles.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.feeBreakdown(money(preview.commissionMinor), money(preview.commissionVatMinor)),
              style: context.textStyles.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
