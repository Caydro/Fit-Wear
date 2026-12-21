import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// S02: the installed version is below the minimum the API supports.
class ForceUpdateView extends StatelessWidget {
  const ForceUpdateView({super.key, this.onUpdate});

  /// Opens the store page; null when no store link is configured yet.
  final VoidCallback? onUpdate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: StatusView(
            icon: Icons.system_update_rounded,
            title: l10n.forceUpdateTitle,
            message: l10n.forceUpdateBody,
            actionLabel: onUpdate == null ? null : l10n.forceUpdateAction,
            onAction: onUpdate,
          ),
        ),
      ),
    );
  }
}

/// S02 (variant): the API is in maintenance mode.
class MaintenanceView extends StatelessWidget {
  const MaintenanceView({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: StatusView(
            icon: Icons.construction_rounded,
            title: l10n.maintenanceTitle,
            message: l10n.maintenanceBody,
            actionLabel: l10n.retry,
            onAction: onRetry,
          ),
        ),
      ),
    );
  }
}
