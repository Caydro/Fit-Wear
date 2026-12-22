import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:material_ui/material_ui.dart';

/// For pages a link or notification can open directly: with nothing to go back to, offers Home.
/// Otherwise null, so the app bar shows its usual back button.
Widget? homeLeading(BuildContext context) => Navigator.of(context).canPop()
    ? null
    : IconButton(
        tooltip: context.l10n.navHome,
        icon: const Icon(Icons.home_outlined),
        onPressed: () => const HomeRoute().go(context),
      );
