import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded white card grouping list rows (profile, settings).
class SectionCard extends StatelessWidget {
  const SectionCard({required this.children, super.key, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs, bottom: AppSpacing.xs),
            child: Text(
              title!,
              style: context.textStyles.titleSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        // Shadow outside, Material inside: list tiles paint their ink on the Material,
        // so a coloured DecoratedBox here would hide the tap ripple.
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            boxShadow: context.tokens.softShadow,
          ),
          child: Material(
            color: context.colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadii.card),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1)
                    const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One row of a [SectionCard]: icon, title and usually an arrow.
class SectionTile extends StatelessWidget {
  const SectionTile({
    required this.icon,
    required this.title,
    super.key,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? context.colors.error : null;
    return ListTile(
      minTileHeight: AppSizes.buttonHeight + AppSpacing.sm,
      leading: Icon(icon, color: color),
      title: Text(title, style: context.textStyles.bodyLarge?.copyWith(color: color)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing ?? (onTap == null ? null : const Icon(Icons.chevron_right_rounded)),
      onTap: onTap,
    );
  }
}
