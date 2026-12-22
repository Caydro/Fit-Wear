import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/location_permission_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S05: why FitWear asks for location, before the system prompt appears.
class LocationPermissionView extends StatelessWidget {
  const LocationPermissionView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<LocationPermissionViewModel>();
    return BlocConsumer<LocationPermissionViewModel, LocationPermissionState>(
      listener: (context, state) {
        switch (state.step) {
          case PermissionStep.granted:
            const HomeRoute().go(context);
          case PermissionStep.denied:
            const CityPickerRoute().go(context);
          case PermissionStep.asking || PermissionStep.requesting:
            break;
        }
      },
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: StatusView(
                  icon: Icons.location_on_outlined,
                  title: l10n.locationExplainTitle,
                  message: l10n.locationExplainBody,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: CenteredContent(
                  maxWidth: Breakpoints.narrowContentWidth,
                  child: Column(
                    children: [
                      AppButton(
                        label: l10n.allowLocation,
                        isLoading: state.step == PermissionStep.requesting,
                        onPressed: viewModel.allow,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppButton(
                        label: l10n.chooseCityInstead,
                        variant: AppButtonVariant.text,
                        onPressed: viewModel.chooseCityInstead,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
