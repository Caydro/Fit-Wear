import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/utils/money_format.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/section_card.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_labels.dart';
import 'package:fit_wear/features/wallet/domain/wallet_models.dart';
import 'package:fit_wear/features/wallet/ui/wallet_view_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

String _entryLabel(AppLocalizations l10n, String type) => switch (type) {
  'escrow_released' => l10n.walletEntrySale,
  'payout_requested' => l10n.walletEntryPayout,
  'payout_reversed' => l10n.walletEntryPayoutReturned,
  _ => l10n.walletEntryOther,
};

String _payoutStatusLabel(AppLocalizations l10n, PayoutStatus status) => switch (status) {
  PayoutStatus.requested => l10n.payoutRequested,
  PayoutStatus.approved => l10n.payoutApproved,
  PayoutStatus.paid => l10n.payoutPaid,
  PayoutStatus.rejected => l10n.payoutRejected,
  PayoutStatus.failed => l10n.payoutFailed,
};

/// S50 wallet: what you can withdraw, what is still held, and the history.
class WalletView extends StatelessWidget {
  const WalletView({required this.onWithdraw, required this.onOpenInvoices, super.key});

  /// Opens the payout form; true when a payout was requested.
  final Future<bool> Function(BuildContext context, WalletSummary summary) onWithdraw;
  final void Function(BuildContext context) onOpenInvoices;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wallet = context.read<WalletViewModel>();
    final entries = context.read<WalletEntriesViewModel>();
    Future<void> reload() async {
      await Future.wait([wallet.load(), entries.refresh()]);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.walletTitle),
        actions: [
          IconButton(
            tooltip: l10n.invoicesTitle,
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => onOpenInvoices(context),
          ),
        ],
      ),
      body: BlocBuilder<WalletViewModel, WalletState>(
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading => const Center(child: FwLoader()),
          LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: wallet.load),
          LoadStatus.ready => RefreshIndicator(
            onRefresh: reload,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                _Balances(summary: state.summary!),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.walletWithdraw,
                  onPressed: state.summary!.canWithdraw
                      ? () async {
                          if (await onWithdraw(context, state.summary!)) await reload();
                        }
                      : null,
                ),
                if (!state.summary!.canWithdraw)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      l10n.walletMinimum(money(context, state.summary!.payoutMinimum)),
                      textAlign: TextAlign.center,
                      style: context.textStyles.bodySmall,
                    ),
                  ),
                if (state.payouts.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SectionCard(
                    title: l10n.walletPayouts,
                    children: [
                      for (final payout in state.payouts)
                        ListTile(
                          title: Text(money(context, payout.net)),
                          subtitle: Text(
                            [
                              _payoutStatusLabel(l10n, payout.status),
                              ?payout.destinationHint,
                            ].join(' · '),
                          ),
                          trailing: payout.createdAt == null
                              ? null
                              : Text(
                                  DateFormat.MMMd(Localizations.localeOf(context).languageCode)
                                      .format(payout.createdAt!.toLocal()),
                                ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text(l10n.walletHistory, style: context.textStyles.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                BlocBuilder<WalletEntriesViewModel, PagedState<WalletEntry>>(
                  builder: (context, page) {
                    if (page.status == LoadStatus.loading && page.items.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Center(child: FwLoader()),
                      );
                    }
                    if (page.items.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(l10n.walletHistoryEmpty, textAlign: TextAlign.center),
                      );
                    }
                    return Column(
                      children: [
                        for (final entry in page.items)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(_entryLabel(l10n, entry.type)),
                            subtitle: entry.at == null
                                ? null
                                : Text(
                                    DateFormat.MMMd(Localizations.localeOf(context).languageCode)
                                        .add_jm()
                                        .format(entry.at!.toLocal()),
                                  ),
                            trailing: Text(
                              money(context, entry.amount),
                              style: context.textStyles.titleSmall?.copyWith(
                                color: entry.amount.amountMinor >= 0
                                    ? context.tokens.success
                                    : context.colors.onSurface,
                              ),
                            ),
                          ),
                        if (page.hasMore)
                          TextButton(onPressed: entries.loadMore, child: Text(l10n.walletMore)),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        },
      ),
    );
  }
}

class _Balances extends StatelessWidget {
  const _Balances({required this.summary});

  final WalletSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.walletAvailable, style: context.textStyles.labelLarge),
            Text(money(context, summary.available), style: context.textStyles.displaySmall),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(Icons.lock_clock_outlined, size: AppSpacing.md),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Text(
                    l10n.walletPending(money(context, summary.pending)),
                    style: context.textStyles.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// S51 withdraw form.
class PayoutFormView extends StatelessWidget {
  const PayoutFormView({required this.onDone, super.key});

  final void Function(BuildContext context) onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<PayoutFormViewModel>();
    final language = Localizations.localeOf(context).languageCode;
    return BlocConsumer<PayoutFormViewModel, PayoutFormState>(
      listenWhen: (a, b) =>
          (b.result != null && a.result == null) || (b.failure != null && a.failure != b.failure),
      listener: (context, state) {
        if (state.result != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.payoutSent)));
          onDone(context);
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.failure!.localizedMessage(l10n))));
        }
      },
      builder: (context, state) {
        final problems = state.showProblems ? state.problems : const <PayoutField>{};
        String? error(PayoutField field, String text) => problems.contains(field) ? text : null;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.walletWithdraw)),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                l10n.walletAvailableAmount(money(context, state.summary.available)),
                style: context.textStyles.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: ValueKey(state.amountMinor == state.summary.available.amountMinor),
                initialValue: state.amountMinor == null ? '' : formatMoneyInput(state.amountMinor!),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: l10n.payoutAmount,
                  errorText: error(
                    PayoutField.amount,
                    l10n.payoutAmountError(money(context, state.summary.payoutMinimum)),
                  ),
                  suffixIcon: TextButton(onPressed: viewModel.useAll, child: Text(l10n.payoutAll)),
                ),
                onChanged: (text) => viewModel.setAmount(parseMoneyInput(text)),
              ),
              if (state.summary.payoutFee.amountMinor > 0 && (state.amountMinor ?? 0) > 0)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    l10n.payoutYouReceive(
                      formatMoney(state.netMinor, state.summary.available.currency, language),
                      money(context, state.summary.payoutFee),
                    ),
                    style: context.textStyles.bodySmall,
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<PayoutMethod>(
                segments: [
                  ButtonSegment(
                    value: PayoutMethod.mobileWallet,
                    label: Text(l10n.payoutMobileWallet),
                  ),
                  ButtonSegment(value: PayoutMethod.bankAccount, label: Text(l10n.payoutBank)),
                ],
                selected: {state.method},
                onSelectionChanged: (s) => viewModel.setMethod(s.first),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                initialValue: state.accountName,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.payoutAccountName,
                  errorText: error(PayoutField.accountName, l10n.payoutRequired),
                ),
                onChanged: viewModel.setAccountName,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (state.method == PayoutMethod.mobileWallet)
                TextFormField(
                  initialValue: state.walletPhone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n.payoutWalletPhone,
                    errorText: error(PayoutField.walletPhone, l10n.payoutPhoneError),
                  ),
                  onChanged: viewModel.setWalletPhone,
                )
              else ...[
                TextFormField(
                  initialValue: state.bankName,
                  decoration: InputDecoration(
                    labelText: l10n.payoutBankName,
                    errorText: error(PayoutField.bankName, l10n.payoutRequired),
                  ),
                  onChanged: viewModel.setBankName,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  initialValue: state.iban,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: l10n.payoutIban,
                    hintText: 'EG00 0000 0000 0000 0000 0000 0000 0',
                    errorText: error(PayoutField.iban, l10n.payoutIbanError),
                  ),
                  onChanged: viewModel.setIban,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Text(l10n.payoutReviewNote, style: context.textStyles.bodySmall),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: AppButton(
                label: l10n.walletWithdraw,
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

/// Receipts and invoices; each opens as a PDF.
class InvoicesView extends StatelessWidget {
  const InvoicesView({required this.onOpenPdf, super.key});

  final Future<void> Function(Uri url) onOpenPdf;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<InvoicesViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.invoicesTitle)),
      body: BlocBuilder<InvoicesViewModel, PagedState<InvoiceSummary>>(
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading when state.items.isEmpty => const Center(child: FwLoader()),
          LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.refresh),
          _ when state.isEmpty => EmptyView(
            icon: Icons.receipt_long_outlined,
            title: l10n.invoicesEmpty,
          ),
          _ => RefreshIndicator(
            onRefresh: viewModel.refresh,
            child: ListView.separated(
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final invoice = state.items[index];
                return ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text(
                    invoice.type == 'receipt' ? l10n.invoiceReceipt : l10n.invoiceCommission,
                  ),
                  subtitle: Text(
                    '${invoice.number} · ${DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(invoice.issuedAt.toLocal())}',
                  ),
                  trailing: Text(money(context, invoice.total)),
                  onTap: () async {
                    final link = await viewModel.linkFor(invoice);
                    final url = link.valueOrNull;
                    if (url != null) {
                      await onOpenPdf(url);
                    } else if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(l10n.errorServer)));
                    }
                  },
                );
              },
            ),
          ),
        },
      ),
    );
  }
}
