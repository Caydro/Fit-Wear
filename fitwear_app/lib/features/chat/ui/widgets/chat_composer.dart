import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// Message field. Photo and meeting-place buttons sit inside it and make room for the text
/// once the member starts writing.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onPhoto,
    required this.onMeeting,
    required this.onTyping,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;
  final VoidCallback onPhoto;

  /// Null while a suggestion is on its way.
  final VoidCallback? onMeeting;
  final VoidCallback onTyping;

  static const _maxLength = 2000;
  static const _maxLines = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final isLight = Theme.of(context).brightness == Brightness.light;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: CenteredContent(
            child: ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) {
                final isEmpty = value.text.trim().isEmpty;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isLight
                              ? colors.surfaceContainerLowest
                              : colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(AppSizes.minTapTarget / 2),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller,
                                focusNode: focusNode,
                                minLines: 1,
                                maxLines: _maxLines,
                                maxLength: _maxLength,
                                textCapitalization: TextCapitalization.sentences,
                                decoration: InputDecoration(
                                  hintText: l10n.chatHint,
                                  counterText: '',
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                ),
                                onChanged: (_) => onTyping(),
                              ),
                            ),
                            if (isEmpty) ...[
                              IconButton(
                                tooltip: l10n.meetingSuggest,
                                icon: const Icon(Icons.add_location_alt_outlined),
                                onPressed: onMeeting,
                              ),
                              IconButton(
                                tooltip: l10n.chatSendPhoto,
                                icon: const Icon(Icons.photo_outlined),
                                onPressed: onPhoto,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton.filled(
                      tooltip: l10n.chatSend,
                      constraints: const BoxConstraints.tightFor(
                        width: AppSizes.minTapTarget,
                        height: AppSizes.minTapTarget,
                      ),
                      icon: const Icon(Icons.send_rounded),
                      onPressed: isEmpty ? null : onSend,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
