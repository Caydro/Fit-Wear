import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// The message to show under [field]: the server's, else the local check's
/// (only after the member tried to continue).
String? editorFieldError(
  AppLocalizations l10n,
  ListingEditorState state,
  EditorStep step,
  String field,
) {
  final server = state.fieldErrors[field];
  if (server != null) return server;
  if (!state.showStepErrors) return null;
  return switch (state.problemsFor(step)[field]) {
    null => null,
    'photo_required' => l10n.listingPhotoRequired,
    'photos_uploading' => l10n.listingPhotosUploading,
    'title_length' => l10n.listingTitleLength,
    'audience_mismatch' => l10n.listingAudienceMismatch,
    _ => l10n.fieldRequired,
  };
}

/// Section heading with an optional error line underneath.
class EditorSection extends StatelessWidget {
  const EditorSection({required this.title, required this.child, super.key, this.error, this.hint});

  final String title;
  final String? hint;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.textStyles.titleMedium),
        if (hint != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            hint!,
            style: context.textStyles.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        child,
        if (error != null) InlineError(error!),
      ],
    ),
  );
}

/// Selectable card with a title and a one-line explanation (condition, deal type).
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    required this.title,
    required this.selected,
    required this.onTap,
    super.key,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? colors.primaryContainer : colors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.input),
            side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.input),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: colors.primary),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.textStyles.titleSmall),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: context.textStyles.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                    color: selected ? colors.primary : colors.outline,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
