import 'dart:async';
import 'dart:io';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/avatar.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/ui/view_models/chat_view_model.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_labels.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_sheets.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// S40 a chat about one item, with deal cards inline.
class ChatView extends StatefulWidget {
  const ChatView({
    required this.myUserId,
    required this.picker,
    required this.onOpenItem,
    required this.onOpenDeal,
    required this.onOpenPhoto,
    super.key,
    this.onReportMember,
  });

  /// Report the other member of this chat.
  final void Function(BuildContext context, String userId)? onReportMember;

  final String? myUserId;
  final ImagePickerService picker;
  final void Function(BuildContext context, ItemCard item) onOpenItem;
  final void Function(BuildContext context, String dealId) onOpenDeal;
  final void Function(BuildContext context, String url) onOpenPhoto;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _text = TextEditingController();
  final _scroll = ScrollController();

  static const _loadOlderExtent = 300.0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      // The list is reversed: the oldest messages are at the far end.
      if (_scroll.position.extentAfter < _loadOlderExtent) {
        unawaited(context.read<ChatViewModel>().loadOlder());
      }
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text;
    if (text.trim().isEmpty) return;
    _text.clear();
    unawaited(context.read<ChatViewModel>().sendText(text));
  }

  Future<void> _pickPhoto() async {
    final path = await widget.picker.pick(ImageSourceKind.gallery);
    if (path != null && mounted) await context.read<ChatViewModel>().sendPhoto(path);
  }

  Future<void> _toggleBlock(Conversation conversation) async {
    final l10n = context.l10n;
    final viewModel = context.read<ChatViewModel>();
    if (conversation.isBlocked) {
      await viewModel.setBlocked(blocked: false);
      return;
    }
    final ok = await showConfirmDialog(
      context,
      title: l10n.blockTitle(conversation.otherParty.name ?? l10n.someone),
      body: l10n.blockBody,
      confirmLabel: l10n.block,
    );
    if (ok) await viewModel.setBlocked(blocked: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<ChatViewModel>();
    return BlocConsumer<ChatViewModel, ChatState>(
      listenWhen: (a, b) => a.effectId != b.effectId && b.actionFailure != null,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.actionFailure!.localizedMessage(l10n)))),
      builder: (context, state) {
        final conversation = state.conversation;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: conversation == null
                ? null
                : Row(
                    children: [
                      Avatar(
                        size: AppSpacing.xl,
                        url: conversation.otherParty.avatarUrl,
                        name: conversation.otherParty.name,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              conversation.otherParty.name ?? l10n.someone,
                              style: context.textStyles.titleMedium,
                            ),
                            Text(
                              state.otherTyping ? l10n.chatTyping : (conversation.item.title ?? ''),
                              style: context.textStyles.labelSmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
            actions: [
              if (conversation != null)
                PopupMenuButton<String>(
                  onSelected: (value) => switch (value) {
                    'item' => widget.onOpenItem(context, conversation.item),
                    'report' => widget.onReportMember?.call(context, conversation.otherParty.id),
                    _ => unawaited(_toggleBlock(conversation)),
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'item', child: Text(l10n.viewItem)),
                    if (widget.onReportMember != null)
                      PopupMenuItem(value: 'report', child: Text(l10n.report)),
                    PopupMenuItem(
                      value: 'block',
                      child: Text(conversation.isBlocked ? l10n.unblock : l10n.block),
                    ),
                  ],
                ),
            ],
          ),
          body: switch (state.status) {
            LoadStatus.loading => const Center(child: FwLoader()),
            LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.retry),
            LoadStatus.ready => Column(
              children: [
                if (conversation?.openDeal != null)
                  Material(
                    color: context.colors.surfaceContainerHigh,
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.handshake_outlined),
                      title: Text(dealKindLabel(l10n, conversation!.openDeal!.kind)),
                      subtitle: Text(dealStatusLabel(l10n, conversation.openDeal!.status)),
                      trailing: TextButton(
                        onPressed: () => widget.onOpenDeal(context, conversation.openDeal!.id),
                        child: Text(l10n.viewDeal),
                      ),
                    ),
                  ),
                if (conversation != null && !conversation.contactUnlocked)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      0,
                    ),
                    child: Text(
                      l10n.chatContactHidden,
                      textAlign: TextAlign.center,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                Expanded(
                  child: state.messages.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Text(l10n.chatEmpty, textAlign: TextAlign.center),
                          ),
                        )
                      : ListView.builder(
                          controller: _scroll,
                          reverse: true,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: state.messages.length + (state.isLoadingOlder ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= state.messages.length) {
                              return const Padding(
                                padding: EdgeInsets.all(AppSpacing.sm),
                                child: Center(child: FwLoader(size: AppSizes.loaderSmall)),
                              );
                            }
                            final message = state.messages[index];
                            final mine = message.isMine(widget.myUserId);
                            final seen =
                                mine &&
                                index ==
                                    state.messages.indexWhere((m) => m.isMine(widget.myUserId)) &&
                                conversation?.otherReadAt != null &&
                                !conversation!.otherReadAt!.isBefore(message.createdAt);
                            return _MessageBubble(
                              message: message,
                              mine: mine,
                              seen: seen,
                              onOpenDeal: (id) => widget.onOpenDeal(context, id),
                              onOpenPhoto: (url) => widget.onOpenPhoto(context, url),
                              onRetry: () => viewModel.resend(message),
                              onDiscard: () => viewModel.discard(message),
                            );
                          },
                        ),
                ),
                if (conversation?.isBlocked ?? false)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(l10n.chatBlocked, textAlign: TextAlign.center),
                    ),
                  )
                else
                  _Composer(
                    controller: _text,
                    onSend: _send,
                    onPhoto: _pickPhoto,
                    onTyping: viewModel.typing,
                  ),
              ],
            ),
          },
        );
      },
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.onSend,
    required this.onPhoto,
    required this.onTyping,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onPhoto;
  final VoidCallback onTyping;

  static const _maxLength = 2000;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.xs,
          AppSpacing.xs,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              tooltip: l10n.chatSendPhoto,
              icon: const Icon(Icons.photo_outlined),
              onPressed: onPhoto,
            ),
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                maxLength: _maxLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.chatHint,
                  counterText: '',
                  isDense: true,
                ),
                onChanged: (_) => onTyping(),
              ),
            ),
            IconButton.filled(
              tooltip: l10n.chatSend,
              icon: const Icon(Icons.send_rounded),
              onPressed: onSend,
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.mine,
    required this.seen,
    required this.onOpenDeal,
    required this.onOpenPhoto,
    required this.onRetry,
    required this.onDiscard,
  });

  final ChatMessage message;
  final bool mine;
  final bool seen;
  final ValueChanged<String> onOpenDeal;
  final ValueChanged<String> onOpenPhoto;
  final VoidCallback onRetry;
  final VoidCallback onDiscard;

  static const double _maxWidthFactor = 0.78;
  static const double _photoSize = 200;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final time = DateFormat.jm(Localizations.localeOf(context).languageCode)
        .format(message.createdAt.toLocal());

    if (message.type == MessageType.deal && message.deal != null) {
      final card = message.deal!;
      final topUp = topUpLabel(context, card.topUp, card.topUpPayer);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Center(
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.card),
              onTap: card.dealId == null ? null : () => onOpenDeal(card.dealId!),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.handshake_outlined, size: AppSpacing.md, color: colors.primary),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            dealCardTitle(context, card),
                            style: context.textStyles.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    if (topUp != null) Text(topUp, style: context.textStyles.bodySmall),
                    Text(
                      time,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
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

    final background = mine ? colors.primary : colors.surfaceContainerHigh;
    final foreground = mine ? colors.onPrimary : colors.onSurface;
    final content = switch (message.type) {
      MessageType.photo => GestureDetector(
        onTap: message.photoUrl == null ? null : () => onOpenPhoto(message.photoUrl!),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.input),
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
      _ => Text(
        message.body ?? '',
        style: context.textStyles.bodyLarge?.copyWith(color: foreground),
      ),
    };

    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * _maxWidthFactor),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs / 2),
          child: Column(
            crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: message.type == MessageType.photo ? null : background,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                ),
                child: Padding(
                  padding: message.type == MessageType.photo
                      ? EdgeInsets.zero
                      : const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                  child: content,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.sendState == SendState.failed) ...[
                    Text(
                      l10n.chatNotSent,
                      style: context.textStyles.labelSmall?.copyWith(color: colors.error),
                    ),
                    TextButton(onPressed: onRetry, child: Text(l10n.chatRetry)),
                    TextButton(onPressed: onDiscard, child: Text(l10n.chatDiscard)),
                  ] else ...[
                    Text(
                      time,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (mine) ...[
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        message.sendState == SendState.sending
                            ? Icons.schedule_rounded
                            : (seen ? Icons.done_all_rounded : Icons.done_rounded),
                        size: AppSpacing.sm + AppSpacing.xxs,
                        color: seen ? colors.primary : colors.onSurfaceVariant,
                        semanticLabel: seen ? l10n.chatSeen : null,
                      ),
                    ],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
