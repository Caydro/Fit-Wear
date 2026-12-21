import 'dart:async';
import 'dart:math';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/utils/money_format.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_composer_view_model.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_labels.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/listing_labels.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S30 buy, offer, propose an exchange, ask for a free item, or counter.
class DealComposerView extends StatelessWidget {
  const DealComposerView({
    required this.currencyMinorUnit,
    required this.onSent,
    required this.onListItem,
    super.key,
  });

  /// Amounts are typed in whole units (pounds) and sent in minor units.
  final int currencyMinorUnit;
  final void Function(BuildContext context, Deal deal) onSent;
  final void Function(BuildContext context) onListItem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<DealComposerViewModel>();
    return BlocConsumer<DealComposerViewModel, DealComposerState>(
      listenWhen: (a, b) =>
          (b.result != null && a.result == null) ||
          (b.submitFailure != null && a.submitFailure != b.submitFailure),
      listener: (context, state) {
        if (state.result != null) {
          onSent(context, state.result!);
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.submitFailure!.localizedMessage(l10n))));
        }
      },
      builder: (context, state) {
        final title = viewModel.isCounter
            ? l10n.composerCounter
            : switch (state.kind) {
                DealKind.purchase => l10n.composerPurchase,
                DealKind.offer => l10n.composerOffer,
                DealKind.exchange => l10n.composerExchange,
                DealKind.request => l10n.composerRequest,
              };
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: switch (state.status) {
            LoadStatus.loading => const Center(child: FwLoader()),
            LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.load),
            LoadStatus.ready => _Form(
              state: state,
              minorUnit: currencyMinorUnit,
              onListItem: onListItem,
            ),
          },
          bottomNavigationBar: state.status != LoadStatus.ready
              ? null
              : SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: AppButton(
                      label: l10n.composerSend,
                      isLoading: state.isSubmitting,
                      onPressed: viewModel.submit,
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.state, required this.minorUnit, required this.onListItem});

  final DealComposerState state;
  final int minorUnit;
  final void Function(BuildContext context) onListItem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<DealComposerViewModel>();
    final problems = state.showProblems ? state.problems : const <ComposerProblem>{};
    final item = state.item!;
    final language = Localizations.localeOf(context).languageCode;
    final iAm = viewModel.counterOf?.myRole == DealRole.seller ? DealParty.seller : DealParty.buyer;
    final they = iAm == DealParty.buyer ? DealParty.seller : DealParty.buyer;

    String? amountError() => problems.contains(ComposerProblem.amountMissing)
        ? l10n.composerAmountMissing
        : problems.contains(ComposerProblem.amountTooHigh)
        ? l10n.composerAmountTooHigh
        : null;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _ItemSummary(item: item, priceText: priceLabel(l10n, language, item.dealType, item.price)),
        const SizedBox(height: AppSpacing.lg),
        if (state.kind == DealKind.purchase)
          Text(l10n.composerPurchaseNote, style: context.textStyles.bodyMedium),
        if (state.kind == DealKind.request)
          Text(l10n.composerRequestNote, style: context.textStyles.bodyMedium),
        if (state.kind == DealKind.offer) ...[
          _MoneyField(
            label: l10n.composerYourOffer,
            initialMinor: state.amountMinor,
            minorUnit: minorUnit,
            errorText: amountError(),
            helper: item.price == null ? null : l10n.composerListedAt(money(context, item.price!)),
            onChanged: viewModel.setAmount,
          ),
        ],
        if (state.kind == DealKind.exchange) ...[
          if (state.myItems.isNotEmpty || viewModel.counterOf?.myRole != DealRole.seller) ...[
            Text(
              l10n.composerPickItems(DealComposerState.maxExchangeItems),
              style: context.textStyles.titleSmall,
            ),
            if (problems.contains(ComposerProblem.itemsMissing))
              Text(
                l10n.composerItemsMissing,
                style: context.textStyles.bodySmall?.copyWith(color: context.colors.error),
              ),
            const SizedBox(height: AppSpacing.xs),
            if (state.myItems.isEmpty)
              Card(
                child: ListTile(
                  title: Text(l10n.composerNoItems),
                  trailing: TextButton(
                    onPressed: () => onListItem(context),
                    child: Text(l10n.composerListItem),
                  ),
                ),
              )
            else
              _ItemPicker(
                items: state.myItems,
                selected: state.selectedIds,
                onToggle: viewModel.toggleItem,
              ),
          ],
          const SizedBox(height: AppSpacing.lg),
          _MoneyField(
            label: l10n.composerTopUp,
            initialMinor: state.topUpMinor,
            minorUnit: minorUnit,
            onChanged: viewModel.setTopUp,
          ),
          if ((state.topUpMinor ?? 0) > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.composerWhoAdds, style: context.textStyles.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: Text(l10n.composerIAdd),
                  selected: state.topUpPayer == iAm,
                  onSelected: (_) => viewModel.setTopUpPayer(iAm),
                ),
                ChoiceChip(
                  label: Text(l10n.composerTheyAdd),
                  selected: state.topUpPayer == they,
                  onSelected: (_) => viewModel.setTopUpPayer(they),
                ),
              ],
            ),
            if (problems.contains(ComposerProblem.payerMissing))
              Text(
                l10n.composerPayerMissing,
                style: context.textStyles.bodySmall?.copyWith(color: context.colors.error),
              ),
          ],
        ],
        if (!viewModel.isCounter) ...[
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            initialValue: state.message,
            maxLength: 500,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(labelText: l10n.composerMessage),
            onChanged: viewModel.setMessage,
          ),
        ],
      ],
    );
  }
}

class _ItemSummary extends StatelessWidget {
  const _ItemSummary({required this.item, required this.priceText});

  final ItemCard item;
  final String priceText;

  static const double _thumb = 72;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.input),
        child: SizedBox.square(
          dimension: _thumb,
          child: NetworkPhoto(url: item.coverUrl, decodeWidth: _thumb),
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title ?? context.l10n.untitledItem,
              style: context.textStyles.titleMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (priceText.isNotEmpty) Text(priceText, style: context.textStyles.bodyMedium),
            if (item.sizeLabel != null)
              Text(item.sizeLabel!, style: context.textStyles.labelMedium),
          ],
        ),
      ),
    ],
  );
}

class _ItemPicker extends StatelessWidget {
  const _ItemPicker({required this.items, required this.selected, required this.onToggle});

  final List<ItemCard> items;
  final List<String> selected;
  final ValueChanged<String> onToggle;

  static const double _tile = 104;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      for (final item in items)
        Semantics(
          button: true,
          selected: selected.contains(item.id),
          label: item.title,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.input),
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              onToggle(item.id);
            },
            child: SizedBox(
              width: _tile,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.input),
                        child: SizedBox.square(
                          dimension: _tile,
                          child: NetworkPhoto(url: item.coverUrl, decodeWidth: _tile),
                        ),
                      ),
                      PositionedDirectional(
                        top: AppSpacing.xxs,
                        end: AppSpacing.xxs,
                        child: Icon(
                          selected.contains(item.id)
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: selected.contains(item.id)
                              ? context.colors.primary
                              : context.colors.surface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    item.title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.labelSmall,
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

class _MoneyField extends StatelessWidget {
  const _MoneyField({
    required this.label,
    required this.initialMinor,
    required this.minorUnit,
    required this.onChanged,
    this.errorText,
    this.helper,
  });

  final String label;
  final int? initialMinor;
  final int minorUnit;
  final ValueChanged<int?> onChanged;
  final String? errorText;
  final String? helper;

  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: initialMinor == null ? '' : '${initialMinor! ~/ pow(10, minorUnit)}',
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, errorText: errorText, helperText: helper),
    onChanged: (text) => onChanged(parseMoneyInput(text, minorUnit: minorUnit)),
  );
}
