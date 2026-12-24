import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/skeleton.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/settings/domain/models/app_preferences.dart';
import 'package:fit_wear/features/settings/ui/view_models/app_preferences_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Dev/staging tool to review the design system in light/dark and
/// Arabic/English. Not reachable in production builds.
class DesignGalleryView extends StatefulWidget {
  const DesignGalleryView({super.key});

  @override
  State<DesignGalleryView> createState() => _DesignGalleryViewState();
}

class _DesignGalleryViewState extends State<DesignGalleryView> {
  bool _buttonLoading = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = context.textStyles;
    final preferences = context.watch<AppPreferencesViewModel>().state;
    final viewModel = context.read<AppPreferencesViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.designGalleryTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _Section(
            title: l10n.settingsLanguage,
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'ar', label: Text(l10n.languageArabic)),
                ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
              ],
              selected: {preferences.languageCode},
              onSelectionChanged: (value) => viewModel.setLanguage(value.first),
            ),
          ),
          _Section(
            title: l10n.settingsTheme,
            child: SegmentedButton<AppThemePreference>(
              segments: [
                ButtonSegment(value: AppThemePreference.system, label: Text(l10n.themeSystem)),
                ButtonSegment(value: AppThemePreference.light, label: Text(l10n.themeLight)),
                ButtonSegment(value: AppThemePreference.dark, label: Text(l10n.themeDark)),
              ],
              selected: {preferences.theme},
              onSelectionChanged: (value) => viewModel.setTheme(value.first),
            ),
          ),
          _Section(
            title: l10n.galleryColors,
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                _Swatch('primary', colors.primary, colors.onPrimary),
                _Swatch('secondary', colors.secondary, colors.onSecondary),
                _Swatch('primaryContainer', colors.primaryContainer, colors.onPrimaryContainer),
                _Swatch('surface', colors.surface, colors.onSurface),
                _Swatch('surfaceLowest', colors.surfaceContainerLowest, colors.onSurface),
                _Swatch('error', colors.error, colors.onError),
              ],
            ),
          ),
          _Section(
            title: l10n.galleryTypography,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.galleryEmptyTitle, style: text.displaySmall),
                Text(l10n.galleryEmptyTitle, style: text.headlineMedium),
                Text(l10n.galleryEmptyTitle, style: text.titleLarge),
                Text(l10n.galleryEmptyBody, style: text.bodyLarge),
                Text(l10n.galleryEmptyBody, style: text.bodySmall),
                Text(l10n.galleryTextButton, style: text.labelLarge),
              ],
            ),
          ),
          _Section(
            title: l10n.galleryButtons,
            child: Column(
              children: [
                AppButton(
                  label: l10n.galleryPrimaryButton,
                  isLoading: _buttonLoading,
                  onPressed: () => setState(() => _buttonLoading = !_buttonLoading),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n.gallerySecondaryButton,
                  variant: AppButtonVariant.secondary,
                  icon: Icons.swap_horiz_rounded,
                  onPressed: () => setState(() => _buttonLoading = !_buttonLoading),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n.galleryTextButton,
                  variant: AppButtonVariant.text,
                  onPressed: () {},
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(label: l10n.galleryPrimaryButton, onPressed: null),
              ],
            ),
          ),
          _Section(
            title: l10n.galleryLoaders,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FwLoader.small(),
                FwLoader(),
                FwLoader.large(),
                Skeleton(
                  child: Column(
                    children: [
                      SkeletonBox(width: 96, height: 120, radius: AppRadii.card),
                      SizedBox(height: AppSpacing.xs),
                      SkeletonBox(width: 96, height: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _Section(
            title: l10n.galleryStates,
            child: Column(
              children: [
                _Framed(
                  child: EmptyView(
                    title: l10n.galleryEmptyTitle,
                    message: l10n.galleryEmptyBody,
                    actionLabel: l10n.galleryEmptyAction,
                    onAction: () {},
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _Framed(
                  child: ErrorView(failure: const NetworkFailure(), onRetry: () {}),
                ),
                const SizedBox(height: AppSpacing.sm),
                const _Framed(child: ErrorView(failure: CircuitOpenFailure())),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled group of samples.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.textStyles.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    ),
  );
}

/// One theme colour with its name.
class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.background, this.foreground);

  final String name;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    width: 104,
    height: 64,
    padding: const EdgeInsets.all(AppSpacing.xs),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(AppRadii.input),
      border: Border.all(color: context.colors.outlineVariant),
    ),
    child: Text(name, style: context.textStyles.labelSmall?.copyWith(color: foreground)),
  );
}

/// A sample page in a frame, so full-page views fit in the list.
class _Framed extends StatelessWidget {
  const _Framed({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    height: 340,
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppRadii.card),
      boxShadow: context.tokens.softShadow,
    ),
    child: child,
  );
}
