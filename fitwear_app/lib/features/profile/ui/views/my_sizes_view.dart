import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/ui/view_models/my_sizes_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

String audienceLabel(AppLocalizations l10n, String audience) => switch (audience) {
  'women' => l10n.audienceWomen,
  'men' => l10n.audienceMen,
  'unisex' => l10n.audienceUnisex,
  'girls' => l10n.audienceGirls,
  'boys' => l10n.audienceBoys,
  'baby' => l10n.audienceBaby,
  _ => audience,
};

/// "My sizes": tap the sizes you wear; the feed and filters default to them.
class MySizesView extends StatelessWidget {
  const MySizesView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<MySizesViewModel>();
    return BlocConsumer<MySizesViewModel, MySizesState>(
      listenWhen: (previous, current) => previous.saveStatus != current.saveStatus,
      listener: (context, state) {
        final message = switch (state.saveStatus) {
          FormStatus.success => l10n.sizesSaved,
          FormStatus.failure => state.failure?.localizedMessage(l10n),
          _ => null,
        };
        if (message != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.mySizes)),
        body: switch (state.status) {
          LoadStatus.loading => const FwLoadingView(),
          LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.load),
          LoadStatus.ready => Column(
            children: [
              SizedBox(
                height: AppSizes.minTapTarget + AppSpacing.md,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  children: [
                    for (final audience in Audiences.all)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(
                            state.countFor(audience) == 0
                                ? audienceLabel(l10n, audience)
                                : '${audienceLabel(l10n, audience)} · ${state.countFor(audience)}',
                          ),
                          selected: state.audience == audience,
                          onSelected: (_) => viewModel.audienceChanged(audience),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Text(
                      l10n.mySizesHelp,
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    for (final system in state.visibleSystems) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text(system.name, style: context.textStyles.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      if (system.code == 'waist_length')
                        _WaistLengthPicker(system: system, state: state, onToggle: viewModel.toggle)
                      else
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final value in system.values)
                              FilterChip(
                                label: Text(value.label),
                                selected: state.isSelected(value.id),
                                onSelected: (_) => viewModel.toggle(value.id),
                              ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: AppButton(
                    label: l10n.save,
                    isLoading: state.isSaving,
                    onPressed: state.hasChanges ? viewModel.save : null,
                  ),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

/// 189 waist x length values are too many for chips: pick a waist, then lengths.
class _WaistLengthPicker extends StatefulWidget {
  const _WaistLengthPicker({required this.system, required this.state, required this.onToggle});

  final SizeSystem system;
  final MySizesState state;
  final ValueChanged<int> onToggle;

  @override
  State<_WaistLengthPicker> createState() => _WaistLengthPickerState();
}

class _WaistLengthPickerState extends State<_WaistLengthPicker> {
  String? _waist;

  @override
  Widget build(BuildContext context) {
    final values = widget.system.values;
    final waists = <String>{for (final v in values) v.value.split('-').first}.toList();
    final waist = _waist ?? waists.first;
    final lengths = values.where((v) => v.value.startsWith('$waist-')).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: AppSizes.minTapTarget,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final w in waists)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  child: ChoiceChip(
                    label: Text(w),
                    selected: w == waist,
                    onSelected: (_) => setState(() => _waist = w),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final v in lengths)
              FilterChip(
                label: Text(v.value.split('-').last),
                selected: widget.state.isSelected(v.id),
                onSelected: (_) => widget.onToggle(v.id),
              ),
          ],
        ),
      ],
    );
  }
}
