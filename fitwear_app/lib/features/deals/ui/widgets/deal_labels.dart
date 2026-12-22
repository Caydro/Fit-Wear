import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/money_format.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:material_ui/material_ui.dart';

String money(BuildContext context, Money money) =>
    formatMoney(money.amountMinor, money.currency, Localizations.localeOf(context).languageCode);

String dealKindLabel(AppLocalizations l10n, DealKind kind) => switch (kind) {
  DealKind.purchase => l10n.dealKindPurchase,
  DealKind.offer => l10n.dealKindOffer,
  DealKind.exchange => l10n.dealKindExchange,
  DealKind.request => l10n.dealKindRequest,
};

String disputeReasonLabel(AppLocalizations l10n, DisputeReason reason) => switch (reason) {
  DisputeReason.notReceived => l10n.disputeNotReceived,
  DisputeReason.notAsDescribed => l10n.disputeNotAsDescribed,
  DisputeReason.wrongSize => l10n.disputeWrongSize,
  DisputeReason.counterfeit => l10n.disputeCounterfeit,
  DisputeReason.other => l10n.disputeOther,
};

String dealStatusLabel(AppLocalizations l10n, DealStatus status) => switch (status) {
  DealStatus.pending => l10n.dealStatusPending,
  DealStatus.countered => l10n.dealStatusCountered,
  DealStatus.accepted => l10n.dealStatusAccepted,
  DealStatus.awaitingPayment => l10n.dealStatusAwaitingPayment,
  DealStatus.scheduled => l10n.dealStatusScheduled,
  DealStatus.shipped => l10n.dealStatusShipped,
  DealStatus.disputed => l10n.dealStatusDisputed,
  DealStatus.completed => l10n.dealStatusCompleted,
  DealStatus.declined => l10n.dealStatusDeclined,
  DealStatus.expired => l10n.dealStatusExpired,
  DealStatus.cancelled => l10n.dealStatusCancelled,
};

/// One line for a deal card in the chat.
String dealCardTitle(BuildContext context, DealCard card) {
  final l10n = context.l10n;
  final amount = card.amount == null ? null : money(context, card.amount!);
  return switch (card.event) {
    'offer_received' => switch (card.kind) {
      DealKind.purchase => l10n.cardOpenedPurchase(amount ?? ''),
      DealKind.offer => l10n.cardOpenedOffer(amount ?? ''),
      DealKind.exchange => l10n.cardOpenedExchange(card.offeredCount),
      DealKind.request => l10n.cardOpenedRequest,
    },
    'countered' =>
      card.kind == DealKind.exchange
          ? l10n.cardCounteredExchange
          : l10n.cardCounteredAmount(amount ?? ''),
    'accepted' => l10n.cardAccepted,
    'declined' => l10n.cardDeclined,
    'cancelled' => l10n.cardCancelled,
    'scheduled' => l10n.cardScheduled,
    'shipped' => l10n.cardShipped,
    'received' => l10n.cardReceived,
    'completed' => l10n.cardCompleted,
    'expired' => l10n.cardExpired,
    'unavailable' => l10n.cardUnavailable,
    'paid' => l10n.cardPaid,
    'disputed' => l10n.cardDisputed,
    'dispute_withdrawn' => l10n.cardDisputeWithdrawn,
    'dispute_resolved' => l10n.cardDisputeResolved,
    _ => dealKindLabel(l10n, card.kind),
  };
}

String? topUpLabel(BuildContext context, Money? topUp, DealParty? payer) {
  if (topUp == null || payer == null) return null;
  final amount = money(context, topUp);
  return payer == DealParty.buyer
      ? context.l10n.topUpByBuyer(amount)
      : context.l10n.topUpBySeller(amount);
}

/// Text for a notification in the centre.
String notificationText(AppLocalizations l10n, AppNotification n) {
  final name = n.actorName ?? l10n.someone;
  final item = n.itemTitle ?? l10n.untitledItem;
  return switch (n.type) {
    'deal_offer_received' => l10n.notifOfferReceived(name, item),
    'deal_countered' => l10n.notifCountered(name, item),
    'deal_accepted' => l10n.notifAccepted(name, item),
    'deal_declined' => l10n.notifDeclined(name, item),
    'deal_cancelled' => l10n.notifCancelled(name, item),
    'deal_scheduled' => l10n.notifScheduled(name, item),
    'deal_shipped' => l10n.notifShipped(item),
    'deal_received' => l10n.notifReceived(name),
    'deal_completed' => l10n.notifCompleted(item),
    'deal_expired' => l10n.notifExpired(item),
    'deal_unavailable' => l10n.notifUnavailable(item),
    'deal_paid' => l10n.notifPaid(item),
    'deal_disputed' => l10n.notifDisputed(name, item),
    'deal_dispute_withdrawn' => l10n.notifDisputeWithdrawn(name, item),
    'deal_dispute_resolved' => l10n.notifDisputeResolved(item),
    'saved_search_match' => l10n.notifSavedSearch(
      (n.data['count'] as num?)?.toInt() ?? 1,
      n.data['saved_search_name'] as String? ?? '',
    ),
    _ => item,
  };
}

/// Colour-coded status pill.
class DealStatusChip extends StatelessWidget {
  const DealStatusChip({required this.status, super.key});

  final DealStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (status) {
      DealStatus.pending ||
      DealStatus.countered => (colors.tertiaryContainer, colors.onTertiaryContainer),
      DealStatus.accepted ||
      DealStatus.awaitingPayment ||
      DealStatus.scheduled ||
      DealStatus.shipped => (colors.primaryContainer, colors.onPrimaryContainer),
      DealStatus.completed => (colors.secondaryContainer, colors.onSecondaryContainer),
      DealStatus.disputed => (colors.errorContainer, colors.onErrorContainer),
      _ => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs / 2,
        ),
        child: Text(
          dealStatusLabel(context.l10n, status),
          style: context.textStyles.labelSmall?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
