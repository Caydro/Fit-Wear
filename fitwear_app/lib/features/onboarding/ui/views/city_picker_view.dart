import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/skeleton.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/onboarding/ui/view_models/city_picker_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S06: choose a city when location access is off.
class CityPickerView extends StatelessWidget {
  const CityPickerView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<CityPickerViewModel>();
    return BlocConsumer<CityPickerViewModel, CityPickerState>(
      listenWhen: (previous, current) => current.selected != null && previous.selected == null,
      listener: (context, state) => const HomeRoute().go(context),
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.chooseCityTitle)),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.pageGutter(),
                0,
                context.pageGutter(),
                AppSpacing.sm,
              ),
              child: SearchBar(
                hintText: l10n.searchCities,
                leading: const Icon(Icons.search_rounded),
                onChanged: viewModel.queryChanged,
                elevation: const WidgetStatePropertyAll(0),
              ),
            ),
            Expanded(
              child: switch (state.status) {
                LoadStatus.loading => const _CitySkeleton(),
                LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.load),
                LoadStatus.ready when state.visible.isEmpty => EmptyView(
                  icon: Icons.location_city_rounded,
                  title: l10n.noCitiesFound,
                ),
                LoadStatus.ready => ListView.separated(
                  padding: context.listPadding,
                  itemCount: state.visible.length,
                  separatorBuilder: (_, _) =>
                      const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final city = state.visible[index];
                    return ListTile(
                      title: Text(city.name),
                      subtitle: Text(city.governorate),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => viewModel.select(city),
                    );
                  },
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Grey lines while the cities load.
class _CitySkeleton extends StatelessWidget {
  const _CitySkeleton();

  @override
  Widget build(BuildContext context) => Skeleton(
    child: ListView.builder(
      padding: context.listPadding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 8,
      itemBuilder: (_, _) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 160, height: 16),
            SizedBox(height: AppSpacing.xs),
            SkeletonBox(width: 96, height: 12),
          ],
        ),
      ),
    ),
  );
}
