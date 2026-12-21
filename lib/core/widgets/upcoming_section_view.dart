import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// Root of a tab whose feature ships in a later milestone. Honest copy, no
/// fake data; replaced by the real screen when that milestone lands.
class UpcomingSectionView extends StatelessWidget {
  const UpcomingSectionView({required this.title, required this.icon, super.key, this.footer});

  final String title;
  final IconData icon;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          Expanded(
            child: EmptyView(
              icon: icon,
              title: l10n.upcomingSectionTitle(title),
              message: l10n.upcomingSectionBody,
            ),
          ),
          ?footer,
        ],
      ),
    );
  }
}
