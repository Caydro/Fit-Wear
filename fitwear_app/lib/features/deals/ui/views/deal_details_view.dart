import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/home_leading.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/avatar.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/section_card.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/ui/view_models/deal_details_view_model.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_labels.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_sheets.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// S31 one deal: what is on the table, where it stands, and what you can do now.
class DealDetailsView extends StatelessWidget {
  const DealDetailsView({
    required this.paymentsEnabled,
    required this.onOpenItem,
    required this.onOpenChat,
    required this.onCounter,
    required this.shouldShowSafetyTips,
    required this.onOpenCheckout,
    super.key,
  });

  /// Opens the provider's checkout in a browser tab inside the app.
  final Future<void> Function(BuildContext context, CheckoutLink checkout) onOpenCheckout;

  final bool paymentsEnabled;
  final void Function(BuildContext context, ItemCard item) onOpenItem;
  final void Function(BuildContext context, Deal deal) onOpenChat;

  /// Opens the composer in counter mode; true when a counter was sent.
  final Future<bool> Function(BuildContext context, Deal deal) onCounter;

  /// True once per device: show the safety tips before the first meet-up.
  final Future<bool> Function() shouldShowSafetyTips;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<DealDetailsViewModel>();
    return BlocConsumer<DealDetailsViewModel, DealDetailsState>(
      listenWhen: (a, b) => a.effectId != b.effectId,
      listener: (context, state) {
        final checkout = state.checkout;
        if (checkout != null) {
          final viewModel = context.read<DealDetailsViewModel>();
          // Back from the checkout tab: the webhook may already have arrived.
          unawaited(onOpenCheckout(context, checkout).then((_) => viewModel.load(quietly: true)));
          return;
        }
        final text =
            state.actionFailure?.localizedMessage(l10n) ??
            switch (state.done) {
              DealActionDone.accepted => l10n.doneAccepted,
              DealActionDone.declined => l10n.doneDeclined,
              DealActionDone.cancelled => l10n.doneCancelled,
              DealActionDone.scheduled => l10n.doneScheduled,
              DealActionDone.shipped => l10n.doneShipped,
              DealActionDone.received => l10n.doneReceived,
              DealActionDone.reviewed => l10n.doneReviewed,
              DealActionDone.disputed => l10n.doneDisputed,
              DealActionDone.disputeWithdrawn => l10n.doneDisputeWithdrawn,
              null => null,
            };
        if (text != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      },
      builder: (context, state) {
        final deal = state.deal;
        return Scaffold(
          appBar: AppBar(
            leading: homeLeading(context),
            title: Text(l10n.dealTitle),
            actions: [
              if (deal != null)
                IconButton(
                  tooltip: l10n.actionChat,
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                  onPressed: () => onOpenChat(context, deal),
                ),
            ],
          ),
          body: switch (state.status) {
            LoadStatus.loading when deal == null => const Center(child: FwLoader()),
            LoadStatus.failure when deal == null => ErrorView(
              failure: state.failure!,
              onRetry: viewModel.load,
            ),
            _ => RefreshIndicator(
              onRefresh: () => viewModel.load(quietly: true),
              child: ListView(
                padding: context.pagePadding(),
                children: [
                  _Header(deal: deal!),
                  const SizedBox(height: AppSpacing.md),
                  _Items(deal: deal, onOpenItem: onOpenItem),
                  const SizedBox(height: AppSpacing.md),
                  if (deal.payment != null || deal.dispute != null) ...[
                    _Money(deal: deal),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  _Terms(deal: deal),
                  const SizedBox(height: AppSpacing.md),
                  _Timeline(deal: deal),
                ],
              ),
            ),
          },
          bottomNavigationBar: deal == null || deal.actions.isEmpty
              ? null
              : BottomActionBar(
                  child: _Actions(
                    deal: deal,
                    busy: state.busy,
                    onAction: (action) => _onAction(context, deal, action),
                  ),
                ),
        );
      },
    );
  }

  Future<void> _onAction(BuildContext context, Deal deal, DealAction action) async {
    final l10n = context.l10n;
    final viewModel = context.read<DealDetailsViewModel>();
    switch (action) {
      case DealAction.accept:
        await viewModel.accept();
      case DealAction.decline:
        if (await showConfirmDialog(
          context,
          title: l10n.declineTitle,
          confirmLabel: l10n.actionDecline,
        )) {
          await viewModel.decline();
        }
      case DealAction.counter:
        if (await onCounter(context, deal)) await viewModel.load(quietly: true);
      case DealAction.cancel:
        final reason = await showCancelDealDialog(context);
        if (reason != null) await viewModel.cancel(reason: reason);
      case DealAction.arrange:
        if (await shouldShowSafetyTips() && context.mounted) await showSafetyTips(context);
        if (!context.mounted) return;
        final arrangement = await showArrangeSheet(
          context,
          deal: deal,
          paymentsEnabled: paymentsEnabled,
        );
        if (arrangement != null) {
          await viewModel.arrange(
            delivery: arrangement.delivery,
            payment: arrangement.payment,
            note: arrangement.note,
          );
        }
      case DealAction.pay:
        await viewModel.pay();
      case DealAction.dispute:
        final dispute = await showDisputeSheet(context);
        if (dispute != null) await viewModel.openDispute(reason: dispute.$1, details: dispute.$2);
      case DealAction.withdrawDispute:
        final ok = await showConfirmDialog(
          context,
          title: l10n.withdrawDisputeTitle,
          confirmLabel: l10n.actionWithdrawDispute,
        );
        if (ok) await viewModel.withdrawDispute();
      case DealAction.markShipped:
        await viewModel.markShipped();
      case DealAction.confirmReceived:
        final ok = await showConfirmDialog(
          context,
          title: l10n.receivedTitle,
          body: l10n.receivedBody,
          confirmLabel: l10n.confirm,
        );
        if (ok) await viewModel.confirmReceived();
      case DealAction.review:
        final review = await showReviewSheet(context);
        if (review != null) await viewModel.review(rating: review.$1, comment: review.$2);
    }
  }
}

/// Who the deal is with, whose turn it is, and the status.
class _Header extends StatelessWidget {
  const _Header({required this.deal});

  final Deal deal;

  static const double _maxChipFactor = 0.4;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final other = deal.otherParty;
    final expires = deal.expiresAt;
    final language = Localizations.localeOf(context).languageCode;
    final waiting = deal.status.isNegotiating
        ? (deal.isMyTurn ? l10n.dealYourTurn : l10n.dealWaitingFor(other.name ?? l10n.someone))
        : null;
    return Row(
      children: [
        Avatar(size: AppSizes.minTapTarget, url: other.avatarUrl, name: other.name),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(other.name ?? l10n.someone, style: context.textStyles.titleMedium),
              Text(dealKindLabel(l10n, deal.kind), style: context.textStyles.bodySmall),
              if (waiting != null)
                Text(
                  waiting,
                  style: context.textStyles.labelMedium?.copyWith(
                    color: deal.isMyTurn ? context.colors.primary : context.colors.onSurfaceVariant,
                  ),
                ),
              if (expires != null && deal.status.isNegotiating)
                Text(
                  l10n.dealAnswerBy(DateFormat.MMMd(language).add_jm().format(expires.toLocal())),
                  style: context.textStyles.labelSmall,
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        // Long labels at large text sizes wrap instead of pushing the row off screen.
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * _maxChipFactor),
          child: DealStatusChip(status: deal.status),
        ),
      ],
    );
  }
}

/// The item, and what is offered for it.
class _Items extends StatelessWidget {
  const _Items({required this.deal, required this.onOpenItem});

  final Deal deal;
  final void Function(BuildContext context, ItemCard item) onOpenItem;

  static const double _tileWidth = 140;
  static const double _stripHeight = 250;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget strip(List<ItemCard> items) => SizedBox(
      height: _stripHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) => SizedBox(
          width: _tileWidth,
          child: ItemCardTile(item: items[index], onTap: () => onOpenItem(context, items[index])),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.dealTheirItem, style: context.textStyles.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        strip([deal.item]),
        if (deal.offeredItems.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.dealOfferedItems, style: context.textStyles.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          strip(deal.offeredItems),
        ],
      ],
    );
  }
}

/// Price, handover, payment and the message.
class _Terms extends StatelessWidget {
  const _Terms({required this.deal});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final topUp = topUpLabel(context, deal.topUp, deal.topUpPayer);
    final rows = <(String, String)>[
      if (deal.amount != null) (l10n.dealPrice, money(context, deal.amount!)),
      ?(topUp == null ? null : (l10n.dealTerms, topUp)),
      if (deal.deliveryMethod != null)
        (
          l10n.dealHandover,
          [
            if (deal.deliveryMethod == DeliveryMethod.meetup)
              l10n.deliveryMeetup
            else
              l10n.deliveryShipping,
            if (deal.paymentMethod == PaymentMethod.cash) l10n.dealPayCash,
            if (deal.paymentMethod == PaymentMethod.inApp) l10n.dealPayInApp,
            ?deal.arrangementNote,
          ].join('\n'),
        ),
      if (deal.message != null) (l10n.dealMessage, deal.message!),
      if (deal.cancelReason != null) (l10n.dealStatusCancelled, deal.cancelReason!),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return SectionCard(
      title: l10n.dealTerms,
      children: [
        for (final (label, value) in rows)
          ListTile(
            title: Text(label, style: context.textStyles.labelMedium),
            subtitle: Text(value, style: context.textStyles.bodyLarge),
          ),
      ],
    );
  }
}

/// What was paid, where the money is, and any dispute.
class _Money extends StatelessWidget {
  const _Money({required this.deal});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final payment = deal.payment;
    final dispute = deal.dispute;
    String? held;
    if (payment != null) {
      held = switch (payment.status) {
        PaymentStatus.paid || PaymentStatus.partiallyRefunded =>
          payment.payerIsMe ? l10n.paymentHeldPayer : l10n.paymentHeldPayee,
        PaymentStatus.released => l10n.paymentReleased,
        PaymentStatus.refunded => l10n.paymentRefunded,
        PaymentStatus.pending => l10n.paymentPending,
        PaymentStatus.failed => null,
      };
    }
    return SectionCard(
      title: l10n.paymentTitle,
      children: [
        if (payment != null) ...[
          if (payment.item != null) _row(context, l10n.dealPrice, money(context, payment.item!)),
          if (payment.topUp != null) _row(context, l10n.dealTerms, money(context, payment.topUp!)),
          if (payment.protectionFee != null)
            _row(context, l10n.paymentProtection, money(context, payment.protectionFee!)),
          _row(context, l10n.paymentTotal, money(context, payment.total)),
          if (payment.refunded != null)
            _row(context, l10n.paymentRefundedAmount, money(context, payment.refunded!)),
          if (held != null)
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: Text(held, style: context.textStyles.bodyMedium),
            ),
        ],
        if (dispute != null)
          ListTile(
            leading: Icon(Icons.report_outlined, color: context.colors.error),
            title: Text(disputeReasonLabel(l10n, dispute.reason)),
            subtitle: Text(dispute.resolutionNote ?? l10n.disputeUnderReview),
          ),
      ],
    );
  }

  Widget _row(BuildContext context, String label, String value) => ListTile(
    dense: true,
    title: Text(label),
    trailing: Text(value, style: context.textStyles.titleSmall),
  );
}

/// Everything that happened in the deal so far.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.deal});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (deal.events.isEmpty) return const SizedBox.shrink();
    final language = Localizations.localeOf(context).languageCode;
    final format = DateFormat.MMMd(language).add_jm();
    String label(DealEvent event) => switch (event.type) {
      'opened' => dealKindLabel(l10n, deal.kind),
      'countered' => l10n.dealStatusCountered,
      'accepted' => l10n.cardAccepted,
      'declined' => l10n.cardDeclined,
      'cancelled' => l10n.cardCancelled,
      'scheduled' => l10n.cardScheduled,
      'shipped' => l10n.cardShipped,
      'received' => l10n.cardReceived,
      'completed' || 'auto_confirmed' => l10n.cardCompleted,
      'expired' => l10n.cardExpired,
      'unavailable' => l10n.cardUnavailable,
      'paid' => l10n.cardPaid,
      'disputed' => l10n.cardDisputed,
      'dispute_withdrawn' => l10n.cardDisputeWithdrawn,
      'dispute_resolved' => l10n.cardDisputeResolved,
      _ => event.type,
    };
    return SectionCard(
      title: l10n.dealTimeline,
      children: [
        for (final event in deal.events.reversed)
          ListTile(
            dense: true,
            leading: Icon(
              event.byMe ? Icons.person_rounded : Icons.circle_outlined,
              size: AppSpacing.md,
            ),
            title: Text(label(event)),
            trailing: event.at == null
                ? null
                : Text(format.format(event.at!.toLocal()), style: context.textStyles.labelSmall),
          ),
      ],
    );
  }
}

/// The main next step as a button, other choices below it.
class _Actions extends StatelessWidget {
  const _Actions({required this.deal, required this.busy, required this.onAction});

  final Deal deal;
  final DealAction? busy;
  final ValueChanged<DealAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String label(DealAction action) => switch (action) {
      DealAction.accept => l10n.actionAccept,
      DealAction.decline => l10n.actionDecline,
      DealAction.counter => l10n.actionCounter,
      DealAction.cancel => deal.status.isNegotiating ? l10n.actionWithdraw : l10n.actionCancelDeal,
      DealAction.arrange =>
        deal.deliveryMethod == null ? l10n.actionArrange : l10n.actionChangeArrangement,
      DealAction.pay =>
        deal.payment == null
            ? l10n.actionPay
            : l10n.actionPayAmount(money(context, deal.payment!.total)),
      DealAction.dispute => l10n.actionDispute,
      DealAction.withdrawDispute => l10n.actionWithdrawDispute,
      DealAction.markShipped => l10n.actionMarkShipped,
      DealAction.confirmReceived => l10n.actionConfirmReceived,
      DealAction.review => l10n.actionReview,
    };

    // The main move first; secondary moves as text buttons.
    const primaryOrder = [
      DealAction.pay,
      DealAction.accept,
      DealAction.confirmReceived,
      DealAction.arrange,
      DealAction.markShipped,
      DealAction.review,
      DealAction.counter,
    ];
    final primary = primaryOrder.where(deal.can).firstOrNull;
    final secondary = DealAction.values.where((a) => a != primary && deal.can(a)).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (primary != null)
          AppButton(
            label: label(primary),
            isLoading: busy == primary,
            onPressed: busy == null ? () => onAction(primary) : null,
          ),
        if (secondary.isNotEmpty)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              for (final action in secondary)
                TextButton(
                  onPressed: busy == null ? () => onAction(action) : null,
                  child: busy == action
                      ? const FwLoader(size: AppSizes.loaderSmall)
                      : Text(label(action)),
                ),
            ],
          ),
      ],
    );
  }
}
