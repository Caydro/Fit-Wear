import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/intro_state.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/intro_view_model.dart';
import 'package:fit_wear/features/onboarding/ui/widgets/intro_animation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S01: shown right after the native splash while startup work runs.
class IntroView extends StatelessWidget {
  const IntroView({required this.onReady, super.key});

  /// Startup is done and the app can open.
  final void Function(BuildContext context) onReady;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<IntroViewModel, IntroState>(
      listenWhen: (previous, current) => previous != current,
      listener: (context, state) {
        switch (state) {
          case IntroReady(:final needsOnboarding):
            needsOnboarding ? const OnboardingRoute().go(context) : onReady(context);
          case IntroForceUpdate(:final storeUrl):
            ForceUpdateRoute(storeUrl: storeUrl).go(context);
          case IntroMaintenance():
            const MaintenanceRoute().go(context);
          case IntroLoading() || IntroFailed():
            break;
        }
      },
      buildWhen: (previous, current) => current is IntroFailed || previous is IntroFailed,
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: switch (state) {
            IntroFailed(:final failure) => ErrorView(
              title: context.l10n.startupFailedTitle,
              failure: failure,
              onRetry: context.read<IntroViewModel>().start,
            ),
            _ => const Center(child: IntroAnimation()),
          },
        ),
      ),
    );
  }
}
