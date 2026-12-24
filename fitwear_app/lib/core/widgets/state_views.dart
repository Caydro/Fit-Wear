import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// Shared layout for empty, error and info screens: illustration, title,
/// message and one clear action. Scrollable, so large text never overflows.
class StatusView extends StatelessWidget {
  const StatusView({
    required this.icon,
    required this.title,
    super.key,
    this.message,
    this.actionLabel,
    this.onAction,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.illustration,
                height: AppSizes.illustration,
                decoration: BoxDecoration(color: colors.primaryContainer, shape: BoxShape.circle),
                child: ExcludeSemantics(
                  child: Icon(
                    icon,
                    size: AppSizes.illustration / 2,
                    color: iconColor ?? colors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message!,
                  style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: actionLabel!, onPressed: onAction, expand: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A list with nothing in it: says what belongs there and offers a way to start.
class EmptyView extends StatelessWidget {
  const EmptyView({
    required this.title,
    super.key,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.checkroom_outlined,
  });

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  @override
  Widget build(BuildContext context) => StatusView(
    icon: icon,
    title: title,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

/// Error state with a retry. The icon and the words carry the meaning, never
/// colour alone (the error red is close to the brand crimson).
class ErrorView extends StatelessWidget {
  const ErrorView({required this.failure, super.key, this.onRetry, this.title});

  final Failure failure;
  final VoidCallback? onRetry;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final icon = switch (failure) {
      NetworkFailure() || TimeoutFailure() => Icons.wifi_off_rounded,
      CircuitOpenFailure() => Icons.cloud_off_rounded,
      RateLimitedFailure() => Icons.hourglass_bottom_rounded,
      _ => Icons.error_outline_rounded,
    };
    return StatusView(
      icon: icon,
      title: title ?? failure.localizedMessage(l10n),
      message: title == null ? null : failure.localizedMessage(l10n),
      actionLabel: onRetry == null ? null : l10n.retry,
      onAction: onRetry,
    );
  }
}
