import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Result of the arrange sheet.
class Arrangement {
  const Arrangement({required this.delivery, this.payment, this.note});

  final DeliveryMethod delivery;
  final PaymentMethod? payment;
  final String? note;
}

/// Asks "are you sure?" with an optional reason. Returns null when the member keeps the deal.
Future<String?> showCancelDealDialog(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _CancelDialog());

/// Asks for a reason before cancelling a deal.
class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _reason = TextEditingController();

  static const _maxLength = 300;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.cancelDealTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.cancelDealBody),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _reason,
            maxLength: _maxLength,
            decoration: InputDecoration(labelText: l10n.cancelReasonHint),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.keep)),
        FilledButton(
          onPressed: () => Navigator.pop(context, _reason.text),
          child: Text(l10n.actionCancelDeal),
        ),
      ],
    );
  }
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String? body,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(dialog.l10n.keep)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(confirmLabel)),
        ],
      ),
    ) ??
    false;

/// The buyer picks meet-up or shipping, and how to pay when money changes hands.
Future<Arrangement?> showArrangeSheet(
  BuildContext context, {
  required Deal deal,
  required bool paymentsEnabled,
}) => showModalBottomSheet<Arrangement>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _ArrangeSheet(deal: deal, paymentsEnabled: paymentsEnabled),
);

/// How the item changes hands and how it is paid.
class _ArrangeSheet extends StatefulWidget {
  const _ArrangeSheet({required this.deal, required this.paymentsEnabled});

  final Deal deal;
  final bool paymentsEnabled;

  @override
  State<_ArrangeSheet> createState() => _ArrangeSheetState();
}

class _ArrangeSheetState extends State<_ArrangeSheet> {
  late DeliveryMethod? _delivery =
      widget.deal.deliveryMethod ??
      (widget.deal.delivery.meetup
          ? DeliveryMethod.meetup
          : (widget.deal.delivery.shipping ? DeliveryMethod.shipping : null));
  late PaymentMethod? _payment = widget.deal.paymentMethod;
  late final _note = TextEditingController(text: widget.deal.arrangementNote);

  static const _noteMax = 500;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _cashAllowed =>
      _delivery == DeliveryMethod.meetup && widget.deal.delivery.allowCashMeetup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final deal = widget.deal;
    final needsPayment = deal.needsPayment;
    if (!_cashAllowed && _payment == PaymentMethod.cash) _payment = null;
    final ready = _delivery != null && (!needsPayment || _payment != null);

    Widget option<T>({
      required T value,
      required T? group,
      required String title,
      required bool enabled,
      required ValueChanged<T> onTap,
      String? subtitle,
    }) => ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: enabled,
      leading: Icon(
        value == group ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      onTap: enabled ? () => setState(() => onTap(value)) : null,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.arrangeTitle, style: context.textStyles.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            option(
              value: DeliveryMethod.meetup,
              group: _delivery,
              title: l10n.deliveryMeetup,
              enabled: deal.delivery.meetup,
              onTap: (v) => _delivery = v,
            ),
            option(
              value: DeliveryMethod.shipping,
              group: _delivery,
              title: l10n.deliveryShipping,
              subtitle: switch (deal.delivery.shippingPaidBy) {
                ShippingPayer.buyer => l10n.shippingBuyerPaysShort,
                ShippingPayer.seller => l10n.shippingSellerPaysShort,
                null => null,
              },
              enabled: deal.delivery.shipping,
              onTap: (v) => _delivery = v,
            ),
            if (needsPayment) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.arrangePayment, style: context.textStyles.titleSmall),
              option(
                value: PaymentMethod.cash,
                group: _payment,
                title: l10n.dealPayCash,
                subtitle: l10n.dealCashNotProtected,
                enabled: _cashAllowed,
                onTap: (v) => _payment = v,
              ),
              option(
                value: PaymentMethod.inApp,
                group: _payment,
                title: l10n.dealPayInApp,
                subtitle: widget.paymentsEnabled ? null : l10n.dealPayInAppSoon,
                enabled: widget.paymentsEnabled,
                onTap: (v) => _payment = v,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _note,
              maxLength: _noteMax,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.arrangeNoteHint),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.confirm,
              onPressed: ready
                  ? () => Navigator.pop(
                      context,
                      Arrangement(
                        delivery: _delivery!,
                        payment: needsPayment ? _payment : null,
                        note: _note.text,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Stars and a short note after a completed deal.
Future<(int, String)?> showReviewSheet(BuildContext context) => showModalBottomSheet<(int, String)>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => const _ReviewSheet(),
);

/// Stars and a comment after a deal.
class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet();

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int _rating = 0;
  final _comment = TextEditingController();

  static const _stars = 5;
  static const _commentMax = 500;
  static const double _starSize = 40;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.reviewTitle, style: context.textStyles.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= _stars; i++)
                IconButton(
                  tooltip: l10n.ratingStars(i),
                  iconSize: _starSize,
                  color: context.colors.primary,
                  icon: Icon(i <= _rating ? Icons.star_rounded : Icons.star_outline_rounded),
                  onPressed: () {
                    unawaited(HapticFeedback.selectionClick());
                    setState(() => _rating = i);
                  },
                ),
            ],
          ),
          TextField(
            controller: _comment,
            maxLength: _commentMax,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(labelText: l10n.reviewHint),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.reviewSend,
            onPressed: _rating == 0 ? null : () => Navigator.pop(context, (_rating, _comment.text)),
          ),
        ],
      ),
    );
  }
}

/// "Report a problem" on a paid deal: a reason and what happened.
Future<(DisputeReason, String)?> showDisputeSheet(BuildContext context) =>
    showModalBottomSheet<(DisputeReason, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _DisputeSheet(),
    );

/// Reporting a problem with a paid item.
class _DisputeSheet extends StatefulWidget {
  const _DisputeSheet();

  @override
  State<_DisputeSheet> createState() => _DisputeSheetState();
}

class _DisputeSheetState extends State<_DisputeSheet> {
  DisputeReason? _reason;
  final _details = TextEditingController();

  static const _detailsMax = 2000;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  String _label(AppLocalizations l10n, DisputeReason reason) => switch (reason) {
    DisputeReason.notReceived => l10n.disputeNotReceived,
    DisputeReason.notAsDescribed => l10n.disputeNotAsDescribed,
    DisputeReason.wrongSize => l10n.disputeWrongSize,
    DisputeReason.counterfeit => l10n.disputeCounterfeit,
    DisputeReason.other => l10n.disputeOther,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.disputeTitle, style: context.textStyles.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.disputeNote, style: context.textStyles.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final reason in DisputeReason.values)
                  ChoiceChip(
                    label: Text(_label(l10n, reason)),
                    selected: _reason == reason,
                    onSelected: (_) => setState(() => _reason = reason),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _details,
              maxLength: _detailsMax,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(labelText: l10n.disputeDetailsHint),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.disputeSend,
              onPressed: _reason == null
                  ? null
                  : () => Navigator.pop(context, (_reason!, _details.text)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown before the first meet-up. Returns once the member has read it.
Future<void> showSafetyTips(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (sheet) {
    final l10n = sheet.l10n;
    Widget tip(IconData icon, String text) => ListTile(leading: Icon(icon), title: Text(text));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.safetyTitle, style: sheet.textStyles.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            tip(Icons.groups_outlined, l10n.safetyPublic),
            tip(Icons.search_rounded, l10n.safetyCheck),
            tip(Icons.verified_user_outlined, l10n.safetyInApp),
            const SizedBox(height: AppSpacing.sm),
            AppButton(label: l10n.safetyOk, onPressed: () => Navigator.pop(sheet)),
          ],
        ),
      ),
    );
  },
);
