import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_credit.dart';
import 'package:fit_wear/core/widgets/section_card.dart';
import 'package:fit_wear/features/auth/ui/view_models/session_view_model.dart';
import 'package:fit_wear/features/settings/domain/models/app_preferences.dart';
import 'package:fit_wear/features/settings/ui/view_models/app_preferences_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S46: language, appearance, legal pages, and account deletion.
class SettingsView extends StatelessWidget {
  const SettingsView({required this.appVersion, super.key});

  final String appVersion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefs = context.watch<AppPreferencesViewModel>().state;
    final viewModel = context.read<AppPreferencesViewModel>();
    final signedIn = context.watch<SessionViewModel>().state.isSignedIn;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: context.pagePadding(),
        children: [
          Text(l10n.settingsLanguage, style: context.textStyles.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'ar', label: Text(l10n.languageArabic)),
              ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
            ],
            selected: {prefs.languageCode},
            onSelectionChanged: (value) => viewModel.setLanguage(value.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.settingsTheme, style: context.textStyles.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          SegmentedButton<AppThemePreference>(
            segments: [
              ButtonSegment(value: AppThemePreference.system, label: Text(l10n.themeSystem)),
              ButtonSegment(value: AppThemePreference.light, label: Text(l10n.themeLight)),
              ButtonSegment(value: AppThemePreference.dark, label: Text(l10n.themeDark)),
            ],
            selected: {prefs.theme},
            onSelectionChanged: (value) => viewModel.setTheme(value.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            title: l10n.aboutSection,
            children: [
              SectionTile(
                icon: Icons.description_outlined,
                title: l10n.termsOfUse,
                onTap: () => const LegalRoute(slug: 'terms').push<void>(context),
              ),
              SectionTile(
                icon: Icons.privacy_tip_outlined,
                title: l10n.privacyPolicy,
                onTap: () => const LegalRoute(slug: 'privacy').push<void>(context),
              ),
              SectionTile(
                icon: Icons.gavel_rounded,
                title: l10n.openSourceLicences,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: l10n.appName,
                  applicationVersion: appVersion,
                ),
              ),
              SectionTile(
                icon: Icons.info_outline_rounded,
                title: l10n.appVersion,
                trailing: Text(appVersion),
              ),
            ],
          ),
          if (signedIn) ...[
            const SizedBox(height: AppSpacing.lg),
            SectionCard(
              children: [
                SectionTile(
                  icon: Icons.delete_forever_outlined,
                  title: l10n.deleteAccount,
                  destructive: true,
                  onTap: () => const DeleteAccountRoute().push<void>(context),
                ),
              ],
            ),
          ],
          const AppCredit(),
        ],
      ),
    );
  }
}
