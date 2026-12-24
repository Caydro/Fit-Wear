import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/ui/widgets/hang_tag_card.dart';
import 'package:material_ui/material_ui.dart';

/// What to call a place: its name, else its address, else "point on the map".
String meetingPlaceName(AppLocalizations l10n, MeetingPlace? place) =>
    place?.name ?? place?.address ?? l10n.meetingPointOnMap;

/// "You suggested a meeting place", "Nour agreed on the meeting place"...
String meetingCardTitle(
  AppLocalizations l10n,
  MeetingEvent event, {
  required bool mine,
  String? otherName,
}) {
  final name = otherName ?? l10n.someone;
  return switch (event) {
    MeetingEvent.proposed => mine ? l10n.meetingYouSuggested : l10n.meetingTheySuggested(name),
    MeetingEvent.accepted => mine ? l10n.meetingYouAccepted : l10n.meetingTheyAccepted(name),
    MeetingEvent.declined => mine ? l10n.meetingYouDeclined : l10n.meetingTheyDeclined(name),
    MeetingEvent.withdrawn => mine ? l10n.meetingYouWithdrew : l10n.meetingTheyWithdrew(name),
    MeetingEvent.removed => mine ? l10n.meetingYouRemoved : l10n.meetingTheyRemoved(name),
  };
}

/// Pinned above the messages: the agreed place, and any open suggestion under it.
class MeetingBanner extends StatelessWidget {
  const MeetingBanner({
    required this.conversation,
    required this.myUserId,
    required this.isBusy,
    required this.onOpen,
    required this.onAccept,
    required this.onClose,
    required this.onSuggest,
    super.key,
  });

  final Conversation conversation;
  final String? myUserId;

  /// An answer is on its way: the buttons wait.
  final bool isBusy;
  final ValueChanged<MeetingPlace> onOpen;
  final ValueChanged<MeetingPlace> onAccept;

  /// Decline, withdraw or unpin.
  final ValueChanged<MeetingPlace> onClose;
  final VoidCallback onSuggest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pinned = conversation.pinnedMeeting;
    final proposed = conversation.proposedMeeting;
    if (pinned == null && proposed == null) return const SizedBox.shrink();
    final mine = proposed != null && proposed.proposedBy == myUserId;
    // A blocked chat is read-only.
    final canAct = !isBusy && !conversation.isBlocked;
    return Material(
      color: context.colors.secondaryContainer,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pinned != null)
            _MeetingRow(
              icon: Icons.push_pin_rounded,
              title: l10n.meetingPinned,
              place: meetingPlaceName(l10n, pinned),
              onTap: () => onOpen(pinned),
              actions: [
                PopupMenuButton<VoidCallback>(
                  enabled: canAct,
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: onSuggest, child: Text(l10n.meetingChange)),
                    PopupMenuItem(value: () => onClose(pinned), child: Text(l10n.meetingRemove)),
                  ],
                ),
              ],
            ),
          if (proposed != null)
            _MeetingRow(
              icon: Icons.place_outlined,
              title: mine ? l10n.meetingWaiting : l10n.meetingMeetHere,
              place: meetingPlaceName(l10n, proposed),
              onTap: () => onOpen(proposed),
              actions: mine
                  ? [
                      TextButton(
                        onPressed: canAct ? () => onClose(proposed) : null,
                        child: Text(l10n.meetingWithdraw),
                      ),
                    ]
                  : [
                      IconButton(
                        tooltip: l10n.meetingDecline,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: canAct ? () => onClose(proposed) : null,
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(AppSizes.minTapTarget, AppSizes.loaderMedium),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        ),
                        onPressed: canAct ? () => onAccept(proposed) : null,
                        child: Text(l10n.meetingAccept),
                      ),
                    ],
            ),
        ],
      ),
    );
  }
}

/// One line of the meeting banner.
class _MeetingRow extends StatelessWidget {
  const _MeetingRow({
    required this.icon,
    required this.title,
    required this.place,
    required this.onTap,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String place;
  final VoidCallback onTap;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSecondaryContainer;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          context.pageGutter(),
          AppSpacing.xxs,
          context.pageGutter(AppSpacing.xs),
          AppSpacing.xxs,
        ),
        child: Row(
          children: [
            Icon(icon, color: context.colors.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textStyles.labelSmall?.copyWith(color: color),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    place,
                    style: context.textStyles.titleSmall?.copyWith(color: color),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// A meeting-place event inside the conversation. Answers live in the banner, so an old
/// card can never accept a suggestion that was replaced since.
class MeetingCardTile extends StatelessWidget {
  const MeetingCardTile({
    required this.card,
    required this.mine,
    required this.time,
    required this.onOpen,
    super.key,
    this.otherName,
  });

  final MeetingCard card;
  final bool mine;
  final String? otherName;
  final String time;
  final ValueChanged<MeetingPlace> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = card.place;
    final isAgreed = card.event == MeetingEvent.accepted;
    return HangTagCard(
      icon: isAgreed ? Icons.push_pin_rounded : Icons.place_outlined,
      title: meetingCardTitle(l10n, card.event, mine: mine, otherName: otherName),
      lines: [
        meetingPlaceName(l10n, place),
        if (place?.name != null && place?.address != null) place!.address!,
      ],
      time: time,
      highlighted: isAgreed,
      onTap: place == null ? null : () => onOpen(place),
    );
  }
}
