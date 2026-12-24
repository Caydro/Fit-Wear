import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/features/settings/ui/view_models/app_preferences_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S04 + S03: choose the language, then three short pages about FitWear.
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _controller = PageController();
  int _page = 0;

  static const _pageCount = 4;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pageCount - 1) {
      const LocationPermissionRoute().go(context);
      return;
    }
    _controller.nextPage(
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.slow,
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = [
      const _LanguagePage(),
      _InfoPage(
        icon: Icons.checkroom_rounded,
        title: l10n.onboardingListTitle,
        body: l10n.onboardingListBody,
      ),
      _InfoPage(
        icon: Icons.swap_horiz_rounded,
        title: l10n.onboardingExchangeTitle,
        body: l10n.onboardingExchangeBody,
      ),
      _InfoPage(
        icon: Icons.verified_user_outlined,
        title: l10n.onboardingSafeTitle,
        body: l10n.onboardingSafeBody,
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _page == 0
                  ? const SizedBox(height: AppSizes.minTapTarget)
                  : TextButton(
                      onPressed: () => const LocationPermissionRoute().go(context),
                      child: Text(l10n.skip),
                    ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (page) => setState(() => _page = page),
                children: pages,
              ),
            ),
            _Dots(count: _pageCount, index: _page),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: CenteredContent(
                maxWidth: Breakpoints.narrowContentWidth,
                child: AppButton(
                  label: _page == _pageCount - 1 ? l10n.getStarted : l10n.next,
                  onPressed: _next,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Choosing Arabic or English.
class _LanguagePage extends StatelessWidget {
  const _LanguagePage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = context.watch<AppPreferencesViewModel>().state.languageCode;
    final viewModel = context.read<AppPreferencesViewModel>();
    return _PageFrame(
      icon: Icons.translate_rounded,
      title: l10n.chooseLanguageTitle,
      body: l10n.chooseLanguageBody,
      footer: Column(
        children: [
          for (final (code, label) in [('ar', l10n.languageArabic), ('en', l10n.languageEnglish)])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _ChoiceCard(
                label: label,
                selected: current == code,
                onTap: () => viewModel.setLanguage(code),
              ),
            ),
        ],
      ),
    );
  }
}

/// One page of the tour.
class _InfoPage extends StatelessWidget {
  const _InfoPage({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => _PageFrame(icon: icon, title: title, body: body);
}

/// The shared layout of the pages: picture, title, text.
class _PageFrame extends StatelessWidget {
  const _PageFrame({required this.icon, required this.title, required this.body, this.footer});

  final IconData icon;
  final String title;
  final String body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: context.pageGutter(AppSpacing.lg, Breakpoints.narrowContentWidth),
      ),
      child: Column(
        children: [
          // On a phone held sideways the choices matter more than the picture.
          if (!context.isShort) ...[
            const SizedBox(height: AppSpacing.xl),
            Container(
              width: AppSizes.introMark,
              height: AppSizes.introMark,
              decoration: BoxDecoration(color: colors.primaryContainer, shape: BoxShape.circle),
              child: Icon(icon, size: AppSizes.introMark / 2.2, color: colors.onPrimaryContainer),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          Semantics(
            header: true,
            child: Text(
              title,
              style: context.textStyles.headlineMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            style: context.textStyles.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          if (footer != null) ...[const SizedBox(height: AppSpacing.xl), footer!],
        ],
      ),
    );
  }
}

/// A large choice that can be on or off.
class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(child: Text(label, style: context.textStyles.titleMedium)),
                Icon(
                  selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: selected ? colors.primary : colors.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Which page of the tour this is.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: AppMotion.medium,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              width: i == index ? AppSpacing.lg : AppSpacing.xs,
              height: AppSpacing.xs,
              decoration: BoxDecoration(
                color: i == index ? colors.primary : colors.outlineVariant,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
            ),
        ],
      ),
    );
  }
}
