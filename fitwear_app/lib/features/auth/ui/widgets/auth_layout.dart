import 'package:fit_wear/core/config/app_assets.dart';
import 'package:fit_wear/core/router/home_leading.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shared layout for the sign-in screens: scrollable, keyboard-safe, centred
/// on tablets, with the FW mark, a serif title and a short subtitle.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    required this.title,
    required this.children,
    super.key,
    this.subtitle,
    this.showMark = false,
    this.actions,
    this.canPop = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final bool showMark;
  final List<Widget>? actions;
  final bool canPop;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    return PopScope(
      canPop: canPop,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: canPop,
          // Browsing needs no account, so there is always a way out.
          leading: canPop ? homeLeading(context) : null,
          actions: actions,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showMark) ...[
                      Center(
                        child: Image.asset(
                          AppAssets.fwMark,
                          width: AppSizes.introMark * 0.7,
                          height: AppSizes.introMark * 0.7,
                          excludeFromSemantics: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    Semantics(header: true, child: Text(title, style: text.headlineMedium)),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        subtitle!,
                        style: text.bodyLarge?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline error line with an icon (never colour alone).
class InlineError extends StatelessWidget {
  const InlineError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline_rounded, size: 18, color: colors.error),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                message,
                style: context.textStyles.bodySmall?.copyWith(color: colors.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
