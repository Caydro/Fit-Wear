import 'dart:async';
import 'dart:io';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';

/// A text or photo message. Messages sent close together join into one block; only the last
/// one shows the time and whether it was seen.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.message,
    required this.mine,
    required this.seen,
    required this.time,
    required this.joinsOlder,
    required this.joinsNewer,
    required this.onOpenPhoto,
    required this.onRetry,
    required this.onDiscard,
    super.key,
    this.explainHiddenContact = false,
  });

  final ChatMessage message;
  final bool mine;
  final bool seen;
  final String time;

  /// Same sender, moments apart: the corners between the two are tightened.
  final bool joinsOlder;
  final bool joinsNewer;

  /// The text has a hidden phone number or link: say why.
  final bool explainHiddenContact;
  final ValueChanged<String> onOpenPhoto;
  final VoidCallback onRetry;
  final VoidCallback onDiscard;

  static const double _maxWidthFactor = 0.82;
  static const double _photoSize = 220;
  static const _round = Radius.circular(AppRadii.card);
  static const _tight = Radius.circular(AppSpacing.xxs);

  BorderRadiusDirectional get _shape => mine
      ? BorderRadiusDirectional.only(
          topStart: _round,
          bottomStart: _round,
          topEnd: joinsOlder ? _tight : _round,
          bottomEnd: _tight,
        )
      : BorderRadiusDirectional.only(
          topEnd: _round,
          bottomEnd: _round,
          topStart: joinsOlder ? _tight : _round,
          bottomStart: _tight,
        );

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = context.l10n.chatCopied;
    unawaited(HapticFeedback.selectionClick());
    await Clipboard.setData(ClipboardData(text: message.body ?? ''));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final failed = message.sendState == SendState.failed;
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * _maxWidthFactor),
          child: Column(
            crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (message.type == MessageType.photo) _photo(context) else _text(context),
              if (explainHiddenContact)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: Text(
                    context.l10n.chatContactHidden,
                    textAlign: mine ? TextAlign.end : TextAlign.start,
                    style: context.textStyles.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              if (failed) _failed(context) else if (!joinsNewer) _meta(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _text(BuildContext context) {
    final colors = context.colors;
    final body = message.body ?? '';
    return GestureDetector(
      onLongPress: () => unawaited(_copy(context)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: mine ? colors.primary : colors.surfaceContainerHigh,
          borderRadius: _shape,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Text(
            body,
            // Arabic and English are mixed freely here: each message reads in its own direction.
            textDirection: Bidi.detectRtlDirectionality(body)
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: context.textStyles.bodyLarge?.copyWith(
              color: mine ? colors.onPrimary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo(BuildContext context) => Semantics(
    button: message.photoUrl != null,
    label: context.l10n.chatPhoto,
    child: GestureDetector(
      onTap: message.photoUrl == null ? null : () => onOpenPhoto(message.photoUrl!),
      child: ClipRRect(
        borderRadius: _shape,
        child: SizedBox.square(
          dimension: _photoSize,
          child: message.localPhotoPath != null
              ? Image.file(
                  File(message.localPhotoPath!),
                  fit: BoxFit.cover,
                  cacheWidth: _photoSize.toInt() * 2,
                )
              : NetworkPhoto(url: message.photoThumbUrl, decodeWidth: _photoSize),
        ),
      ),
    ),
  );

  Widget _meta(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxs, AppSpacing.xxs, AppSpacing.xxs, 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            time,
            style: context.textStyles.labelSmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          if (mine) ...[
            const SizedBox(width: AppSpacing.xxs),
            Icon(
              message.sendState == SendState.sending
                  ? Icons.schedule_rounded
                  : (seen ? Icons.done_all_rounded : Icons.done_rounded),
              size: AppSpacing.md,
              color: seen ? colors.primary : colors.onSurfaceVariant,
              semanticLabel: seen ? l10n.chatSeen : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _failed(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(Icons.error_outline_rounded, size: AppSpacing.md, color: colors.error),
        const SizedBox(width: AppSpacing.xxs),
        Text(l10n.chatNotSent, style: context.textStyles.labelSmall?.copyWith(color: colors.error)),
        TextButton(onPressed: onRetry, child: Text(l10n.chatRetry)),
        TextButton(onPressed: onDiscard, child: Text(l10n.chatDiscard)),
      ],
    );
  }
}

/// Three dots in a bubble while the other member writes. Still when animations are off.
class TypingBubble extends StatefulWidget {
  const TypingBubble({super.key});

  @override
  State<TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<TypingBubble> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: AppMotion.loaderTurn);

  static const _dots = 3;
  static const double _minOpacity = 0.3;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Rises and falls once per turn, each dot a little after the previous one.
  double _opacity(int dot) {
    final phase = (_controller.value - dot / (_dots * 2)) % 1;
    final wave = phase < 0.5 ? 1 - (phase * 4 - 1).abs() : 0.0;
    return _minOpacity + (1 - _minOpacity) * wave;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.chatTyping,
    liveRegion: true,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHigh,
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(AppRadii.card),
            topEnd: Radius.circular(AppRadii.card),
            bottomEnd: Radius.circular(AppRadii.card),
            bottomStart: Radius.circular(AppSpacing.xxs),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xxs,
              children: [
                for (var dot = 0; dot < _dots; dot++)
                  Container(
                    width: AppSpacing.xs,
                    height: AppSpacing.xs,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.onSurfaceVariant.withValues(alpha: _opacity(dot)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
