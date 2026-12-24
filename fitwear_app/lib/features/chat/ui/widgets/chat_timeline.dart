import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/ui/view_models/chat_view_model.dart';
import 'package:fit_wear/features/chat/ui/widgets/hang_tag_card.dart';
import 'package:fit_wear/features/chat/ui/widgets/meeting_place_widgets.dart';
import 'package:fit_wear/features/chat/ui/widgets/message_bubble.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_labels.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

/// The conversation: grouped messages, day headings, a "new" line and deal events.
class ChatTimeline extends StatefulWidget {
  const ChatTimeline({
    required this.state,
    required this.myUserId,
    required this.onLoadOlder,
    required this.onOpenDeal,
    required this.onOpenPhoto,
    required this.onOpenMeeting,
    required this.onRetry,
    required this.onDiscard,
    super.key,
  });

  final ChatState state;
  final String? myUserId;
  final VoidCallback onLoadOlder;
  final ValueChanged<String> onOpenDeal;
  final ValueChanged<String> onOpenPhoto;
  final ValueChanged<MeetingPlace> onOpenMeeting;
  final ValueChanged<ChatMessage> onRetry;
  final ValueChanged<ChatMessage> onDiscard;

  @override
  State<ChatTimeline> createState() => _ChatTimelineState();
}

class _ChatTimelineState extends State<ChatTimeline> {
  final _scroll = ScrollController();

  /// Newest message on screen when the member scrolled away from the bottom; null at the bottom.
  String? _leftAtId;

  static const _loadOlderExtent = 300.0;
  static const _awayExtent = 240.0;
  static const _groupWindow = Duration(minutes: 5);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(ChatTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newest = widget.state.messages.firstOrNull;
    final justSent =
        newest != null &&
        newest.sendState == SendState.sending &&
        newest.id != oldWidget.state.messages.firstOrNull?.id;
    // Whoever writes wants to see it land.
    if (justSent && _leftAtId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _toLatest());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    // The list is reversed: the oldest messages are at the far end.
    if (_scroll.position.extentAfter < _loadOlderExtent) widget.onLoadOlder();
    final isAway = _scroll.offset > _awayExtent;
    if (isAway == (_leftAtId != null)) return;
    setState(() => _leftAtId = isAway ? widget.state.messages.firstOrNull?.id : null);
  }

  void _toLatest() {
    if (!mounted || !_scroll.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(0, duration: AppMotion.slow, curve: Curves.easeOut);
    }
  }

  /// Messages from the other member since scrolling away.
  int get _missed {
    if (_leftAtId == null) return 0;
    return widget.state.messages
        .takeWhile((m) => m.id != _leftAtId)
        .where((m) => !m.isMine(widget.myUserId))
        .length;
  }

  static bool _isBubble(ChatMessage m) =>
      !(m.type == MessageType.deal && m.deal != null) &&
      !(m.type == MessageType.meeting && m.meeting != null);

  /// The server hid a phone number or link in this message.
  bool _hidesContact(ChatMessage m) =>
      !(widget.state.conversation?.contactUnlocked ?? true) && (m.body?.contains(_mask) ?? false);

  static bool _sameDay(ChatMessage a, ChatMessage b) =>
      DateUtils.isSameDay(a.createdAt.toLocal(), b.createdAt.toLocal());

  bool _joins(ChatMessage older, ChatMessage newer) =>
      _isBubble(older) &&
      _isBubble(newer) &&
      !_hidesContact(older) &&
      older.senderId == newer.senderId &&
      newer.id != widget.state.firstUnreadId &&
      _sameDay(older, newer) &&
      newer.createdAt.difference(older.createdAt) < _groupWindow;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final messages = state.messages;
    final leading = state.otherTyping ? 1 : 0;
    return Stack(
      children: [
        ListView.builder(
          controller: _scroll,
          reverse: true,
          padding: EdgeInsets.symmetric(horizontal: context.pageGutter(), vertical: AppSpacing.sm),
          // Typing dots, the messages, then the very start of the chat.
          itemCount: leading + messages.length + 1,
          itemBuilder: (context, position) {
            if (position < leading) {
              return const Padding(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                child: TypingBubble(),
              );
            }
            final index = position - leading;
            return index == messages.length ? _start(context) : _entry(context, index);
          },
        ),
        PositionedDirectional(
          end: context.pageGutter(),
          bottom: AppSpacing.sm,
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.fast,
            child: _leftAtId == null
                ? const SizedBox.shrink()
                : _JumpButton(missed: _missed, onTap: _toLatest),
          ),
        ),
      ],
    );
  }

  /// Above the oldest message: a loader, or the note that opens every chat.
  Widget _start(BuildContext context) {
    final state = widget.state;
    if (state.isLoadingOlder) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.sm),
        child: Center(child: FwLoader(size: AppSizes.loaderSmall)),
      );
    }
    if (state.hasMore || (state.conversation?.contactUnlocked ?? true)) {
      return const SizedBox.shrink();
    }
    return const ContactHiddenNote();
  }

  Widget _entry(BuildContext context, int index) {
    final state = widget.state;
    final message = state.messages[index];
    final older = index + 1 < state.messages.length ? state.messages[index + 1] : null;
    final newer = index > 0 ? state.messages[index - 1] : null;
    final joinsOlder = older != null && _joins(older, message);
    // An older page may still start on the same day, so wait for it before naming the day.
    final startsDay = older == null ? !state.hasMore : !_sameDay(older, message);
    return Column(
      key: ValueKey(message.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (startsDay) _DayHeading(day: message.createdAt.toLocal()),
        if (message.id == state.firstUnreadId) const _NewLine(),
        SizedBox(height: joinsOlder ? AppSpacing.xxs / 2 : AppSpacing.sm),
        _message(
          context,
          message,
          joinsOlder: joinsOlder,
          joinsNewer: newer != null && _joins(message, newer),
        ),
      ],
    );
  }

  Widget _message(
    BuildContext context,
    ChatMessage message, {
    required bool joinsOlder,
    required bool joinsNewer,
  }) {
    final conversation = widget.state.conversation;
    final mine = message.isMine(widget.myUserId);
    final time = DateFormat.jm(Localizations.localeOf(context).languageCode)
        .format(message.createdAt.toLocal());
    final deal = message.deal;
    if (message.type == MessageType.deal && deal != null) {
      final topUp = topUpLabel(context, deal.topUp, deal.topUpPayer);
      return HangTagCard(
        icon: Icons.handshake_outlined,
        title: dealCardTitle(context, deal),
        lines: [?topUp],
        time: time,
        highlighted: _dealMilestones.contains(deal.event),
        onTap: deal.dealId == null ? null : () => widget.onOpenDeal(deal.dealId!),
      );
    }
    final meeting = message.meeting;
    if (message.type == MessageType.meeting && meeting != null) {
      return MeetingCardTile(
        card: meeting,
        mine: mine,
        otherName: conversation?.otherParty.name,
        time: time,
        onOpen: widget.onOpenMeeting,
      );
    }
    final readAt = conversation?.otherReadAt;
    return MessageBubble(
      message: message,
      mine: mine,
      seen: mine && readAt != null && !readAt.isBefore(message.createdAt),
      time: time,
      joinsOlder: joinsOlder,
      joinsNewer: joinsNewer,
      explainHiddenContact: _hidesContact(message),
      onOpenPhoto: widget.onOpenPhoto,
      onRetry: () => widget.onRetry(message),
      onDiscard: () => widget.onDiscard(message),
    );
  }

  /// What the server puts in place of phone numbers and links.
  static const _mask = '•••';
  static const _dealMilestones = {'accepted', 'completed'};
}

/// Why phone numbers and links are missing, said once at the start of the chat.
class ContactHiddenNote extends StatelessWidget {
  const ContactHiddenNote({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Text.rich(
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.xxs),
                child: Icon(Icons.lock_outline_rounded, size: AppSpacing.md, color: color),
              ),
            ),
            TextSpan(text: context.l10n.chatContactHidden),
          ],
        ),
        textAlign: TextAlign.center,
        style: context.textStyles.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

/// "Today", "Yesterday" or a date above the first message of a day.
class _DayHeading extends StatelessWidget {
  const _DayHeading({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final today = DateUtils.dateOnly(DateTime.now());
    final date = DateUtils.dateOnly(day);
    final label = switch (date) {
      _ when date == today => l10n.chatToday,
      _ when date == DateUtils.addDaysToDate(today, -1) => l10n.chatYesterday,
      _ when date.year == today.year => DateFormat.MMMMEEEEd(language).format(day),
      _ => DateFormat.yMMMMd(language).format(day),
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Semantics(
        header: true,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: context.textStyles.labelMedium?.copyWith(color: context.colors.onSurfaceVariant),
        ),
      ),
    );
  }
}

/// Where the member left off last time.
class _NewLine extends StatelessWidget {
  const _NewLine();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primary;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        children: [
          Expanded(child: Divider(color: color)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              context.l10n.chatNewMessages,
              style: context.textStyles.labelMedium?.copyWith(color: color),
            ),
          ),
          Expanded(child: Divider(color: color)),
        ],
      ),
    );
  }
}

/// Back to the newest message, with the number missed while scrolled up.
class _JumpButton extends StatelessWidget {
  const _JumpButton({required this.missed, required this.onTap});

  final int missed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: missed > 0,
    label: Text('$missed'),
    child: DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: context.tokens.softShadow),
      child: IconButton.filledTonal(
        tooltip: context.l10n.chatJumpToLatest,
        constraints: const BoxConstraints.tightFor(
          width: AppSizes.minTapTarget,
          height: AppSizes.minTapTarget,
        ),
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        onPressed: onTap,
      ),
    ),
  );
}
