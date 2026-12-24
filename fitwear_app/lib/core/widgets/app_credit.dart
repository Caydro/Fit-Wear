import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// "v1 made by caydro", the quiet last line of the Profile and Settings pages.
class AppCredit extends StatelessWidget {
  const AppCredit({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
    child: Text(
      context.l10n.appCredit,
      textAlign: TextAlign.center,
      style: context.textStyles.labelMedium?.copyWith(color: context.colors.onSurfaceVariant),
    ),
  );
}
