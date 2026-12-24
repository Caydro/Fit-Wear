import 'dart:async';

import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// How much a button stands out: the main action, a second choice, or a quiet one.
enum AppButtonVariant { primary, secondary, text }

/// The one button for actions. While [isLoading] it shows the brand loader and
/// ignores taps, so a double tap can never submit twice.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expand = true,
    this.haptic = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool expand;

  /// Light haptic tick on press for key actions.
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null && !isLoading;
    final callback = enabled
        ? () {
            if (haptic) unawaited(HapticFeedback.lightImpact());
            onPressed!();
          }
        : null;
    final loaderColor = switch (variant) {
      AppButtonVariant.primary => colors.onPrimary,
      _ => colors.primary,
    };

    final child = AnimatedSwitcher(
      duration: AppMotion.fast,
      child: isLoading
          ? FwLoader.small(key: const ValueKey('loading'), color: loaderColor)
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: AppSpacing.xs)],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    // Two buttons side by side on a small phone wrap rather than cut the action off.
                    maxLines: 2,
                  ),
                ),
              ],
            ),
    );

    // A stretched button has room to spare, or shares a row and needs every bit for its label.
    final padding = expand ? const EdgeInsets.symmetric(horizontal: AppSpacing.xs) : null;
    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        style: FilledButton.styleFrom(padding: padding),
        onPressed: callback,
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        style: OutlinedButton.styleFrom(padding: padding),
        onPressed: callback,
        child: child,
      ),
      AppButtonVariant.text => TextButton(onPressed: callback, child: child),
    };

    return Semantics(
      button: true,
      enabled: enabled,
      label: isLoading ? label : null,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}
