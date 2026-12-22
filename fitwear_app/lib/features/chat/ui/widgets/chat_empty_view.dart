import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/skeleton.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/ui/widgets/chat_timeline.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:material_ui/material_ui.dart';

/// A chat nobody wrote in yet: ready-made first questions for the buyer.
class ChatEmptyView extends StatelessWidget {
  const ChatEmptyView({required this.conversation, required this.onStarter, super.key});

  final Conversation? conversation;

  /// Puts the question in the message field, where it can still be changed.
  final ValueChanged<String> onStarter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chat = conversation;
    final starters = chat == null || chat.isBlocked || chat.myRole != DealRole.buyer
        ? const <String>[]
        : [
            l10n.chatStartAvailable,
            l10n.chatStartCondition,
            if (chat.item.price != null) l10n.chatStartPrice,
            l10n.chatStartMeet,
          ];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Text(
              l10n.chatEmpty,
              textAlign: TextAlign.center,
              style: context.textStyles.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                for (final starter in starters)
                  ActionChip(label: Text(starter), onPressed: () => onStarter(starter)),
              ],
            ),
            if (!(chat?.contactUnlocked ?? true)) ...[
              const SizedBox(height: AppSpacing.md),
              const ContactHiddenNote(),
            ],
          ],
        ),
      ),
    );
  }
}

/// The shape of a conversation while it loads.
class ChatSkeleton extends StatelessWidget {
  const ChatSkeleton({super.key});

  static const _widths = <(double, bool)>[(180, false), (120, false), (200, true), (150, false)];

  @override
  Widget build(BuildContext context) => Skeleton(
    child: ListView(
      reverse: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        for (final (width, mine) in _widths.reversed)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Align(
              alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
              child: SkeletonBox(
                width: width,
                height: AppSizes.loaderMedium,
                radius: AppRadii.card,
              ),
            ),
          ),
      ],
    ),
  );
}
