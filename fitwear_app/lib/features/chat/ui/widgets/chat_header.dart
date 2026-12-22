import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/avatar.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/deals/ui/widgets/deal_labels.dart';
import 'package:material_ui/material_ui.dart';

/// Who you are talking to. Opens their profile.
class ChatMemberTitle extends StatelessWidget {
  const ChatMemberTitle({
    required this.conversation,
    required this.isTyping,
    super.key,
    this.onTap,
  });

  final Conversation conversation;
  final bool isTyping;
  final VoidCallback? onTap;

  static const double _avatar = 40;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final other = conversation.otherParty;
    final subtitle = isTyping ? l10n.chatTyping : other.city;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.input),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          children: [
            Avatar(size: _avatar, url: other.avatarUrl, name: other.name),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    other.name ?? l10n.someone,
                    style: context.textStyles.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: isTyping ? colors.primary : colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The garment this chat is about, always in view, with the deal in play on it.
class ChatItemStrip extends StatelessWidget {
  const ChatItemStrip({
    required this.conversation,
    required this.onOpenItem,
    required this.onOpenDeal,
    super.key,
  });

  final Conversation conversation;
  final VoidCallback onOpenItem;
  final ValueChanged<String> onOpenDeal;

  static const double _photo = 52;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final item = conversation.item;
    final deal = conversation.openDeal;
    return Material(
      color: colors.surface,
      child: InkWell(
        onTap: onOpenItem,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            context.pageGutter(),
            AppSpacing.xs,
            context.pageGutter(AppSpacing.xs),
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.input),
                child: SizedBox.square(
                  dimension: _photo,
                  child: NetworkPhoto(url: item.coverUrl, decodeWidth: _photo),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title ?? l10n.untitledItem,
                      style: context.textStyles.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    if (deal != null)
                      DealStatusChip(status: deal.status)
                    else
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          if (item.price != null)
                            Text(
                              money(context, item.price!),
                              style: context.textStyles.labelLarge?.copyWith(color: colors.primary),
                            ),
                          if (item.sizeLabel != null)
                            Text(
                              item.sizeLabel!,
                              style: context.textStyles.labelLarge?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              if (deal != null)
                TextButton(onPressed: () => onOpenDeal(deal.id), child: Text(l10n.viewDeal))
              else
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
