import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/home_leading.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/ui/view_models/chat_view_model.dart';
import 'package:fit_wear/features/chat/ui/widgets/chat_composer.dart';
import 'package:fit_wear/features/chat/ui/widgets/chat_empty_view.dart';
import 'package:fit_wear/features/chat/ui/widgets/chat_header.dart';
import 'package:fit_wear/features/chat/ui/widgets/chat_timeline.dart';
import 'package:fit_wear/features/chat/ui/widgets/meeting_place_widgets.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_sheets.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S40 a chat about one item, with deal cards inline.
class ChatView extends StatefulWidget {
  const ChatView({
    required this.myUserId,
    required this.picker,
    required this.onOpenItem,
    required this.onOpenDeal,
    required this.onOpenPhoto,
    required this.pickMeetingPlace,
    required this.onOpenMeetingPlace,
    super.key,
    this.onReportMember,
    this.onOpenMember,
    this.isPane = false,
  });

  /// Beside the inbox on a tablet: no way back is needed.
  final bool isPane;

  /// Report the other member of this chat.
  final void Function(BuildContext context, String userId)? onReportMember;

  /// Opens the other member's profile.
  final void Function(BuildContext context, String userId)? onOpenMember;

  final String? myUserId;
  final ImagePickerService picker;
  final void Function(BuildContext context, ItemCard item) onOpenItem;
  final void Function(BuildContext context, String dealId) onOpenDeal;
  final void Function(BuildContext context, String url) onOpenPhoto;

  /// Opens the map for this chat; null when the member backs out.
  final Future<PickedLocation?> Function(BuildContext context, String conversationId)
  pickMeetingPlace;
  final void Function(BuildContext context, MeetingPlace place) onOpenMeetingPlace;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _text = TextEditingController();
  final _textFocus = FocusNode();

  static const _maxHeaderFactor = 0.45;

  @override
  void dispose() {
    _text.dispose();
    _textFocus.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text;
    if (text.trim().isEmpty) return;
    _text.clear();
    unawaited(context.read<ChatViewModel>().sendText(text));
  }

  void _useStarter(String question) {
    _text.value = TextEditingValue(
      text: question,
      selection: TextSelection.collapsed(offset: question.length),
    );
    _textFocus.requestFocus();
  }

  Future<void> _pickPhoto() async {
    final path = await widget.picker.pick(ImageSourceKind.gallery);
    if (path != null && mounted) await context.read<ChatViewModel>().sendPhoto(path);
  }

  Future<void> _suggestMeeting() async {
    final viewModel = context.read<ChatViewModel>();
    final place = await widget.pickMeetingPlace(context, viewModel.conversationId);
    if (place != null && mounted) await viewModel.proposeMeeting(place);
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
    // While writing, or on a phone held sideways, the garment strip folds away to leave room for the messages.
    final isWriting = MediaQuery.viewInsetsOf(context).bottom > 0 || context.isShort;
    return BlocConsumer<ChatViewModel, ChatState>(
      listenWhen: (a, b) => a.effectId != b.effectId && b.actionFailure != null,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.actionFailure!.localizedMessage(l10n)))),
      builder: (context, state) {
        final conversation = state.conversation;
        return Scaffold(
          appBar: AppBar(
            leading: widget.isPane ? null : homeLeading(context),
            titleSpacing: widget.isPane ? null : 0,
            title: conversation == null
                ? null
                : ChatMemberTitle(
                    conversation: conversation,
                    isTyping: state.otherTyping,
                    onTap: widget.onOpenMember == null
                        ? null
                        : () => widget.onOpenMember!(context, conversation.otherParty.id),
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
            LoadStatus.loading => const ChatSkeleton(),
            LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.retry),
            LoadStatus.ready => LayoutBuilder(
              builder: (context, constraints) => Column(
                children: [
                  // Never lets the banners crowd out the messages (open keyboard, large text).
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * _maxHeaderFactor,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (conversation != null)
                            AnimatedSize(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : AppMotion.medium,
                              alignment: Alignment.topCenter,
                              child: isWriting
                                  ? const SizedBox(width: double.infinity)
                                  : ChatItemStrip(
                                      conversation: conversation,
                                      onOpenItem: () =>
                                          widget.onOpenItem(context, conversation.item),
                                      onOpenDeal: (id) => widget.onOpenDeal(context, id),
                                    ),
                            ),
                          if (conversation != null)
                            MeetingBanner(
                              conversation: conversation,
                              myUserId: widget.myUserId,
                              isBusy: state.isMeetingBusy,
                              onOpen: (place) => widget.onOpenMeetingPlace(context, place),
                              onAccept: viewModel.acceptMeeting,
                              onClose: viewModel.closeMeeting,
                              onSuggest: _suggestMeeting,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: state.messages.isEmpty
                        ? ChatEmptyView(conversation: conversation, onStarter: _useStarter)
                        : ChatTimeline(
                            state: state,
                            myUserId: widget.myUserId,
                            onLoadOlder: () => unawaited(viewModel.loadOlder()),
                            onOpenDeal: (id) => widget.onOpenDeal(context, id),
                            onOpenPhoto: (url) => widget.onOpenPhoto(context, url),
                            onOpenMeeting: (place) => widget.onOpenMeetingPlace(context, place),
                            onRetry: viewModel.resend,
                            onDiscard: viewModel.discard,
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
                    ChatComposer(
                      controller: _text,
                      focusNode: _textFocus,
                      onSend: _send,
                      onPhoto: _pickPhoto,
                      onMeeting: state.isMeetingBusy ? null : _suggestMeeting,
                      onTyping: viewModel.typing,
                    ),
                ],
              ),
            ),
          },
        );
      },
    );
  }
}
