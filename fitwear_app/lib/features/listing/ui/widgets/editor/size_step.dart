import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/editor_common.dart';
import 'package:fit_wear/features/listing/ui/widgets/size_guide_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Step 3: the size, in the systems the chosen type uses (letters, EU numbers,
/// waist x length, shoe sizes, kids' ages).
class SizeStep extends StatefulWidget {
  const SizeStep({super.key});

  @override
  State<SizeStep> createState() => _SizeStepState();
}

class _SizeStepState extends State<SizeStep> {
  String? _systemCode;
  String? _waist;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<ListingEditorViewModel>().state;
    final viewModel = context.read<ListingEditorViewModel>();
    final systems = state.allowedSizeSystems;

    if (state.type == null) {
      return EmptyView(icon: Icons.category_outlined, title: l10n.chooseCategoryFirst);
    }
    if (systems.isEmpty) {
      return EmptyView(icon: Icons.check_circle_outline_rounded, title: l10n.noSizeNeeded);
    }

    final selectedSystem = systems
        .where((s) => s.values.any((v) => v.id == state.draft.sizeValueId))
        .firstOrNull;
    final system =
        systems.where((s) => s.code == _systemCode).firstOrNull ?? selectedSystem ?? systems.first;

    return ListView(
      padding: context.pagePadding(),
      children: [
        if (systems.length > 1) ...[
          SegmentedButton<String>(
            segments: [for (final s in systems) ButtonSegment(value: s.code, label: Text(s.name))],
            selected: {system.code},
            onSelectionChanged: (value) => setState(() => _systemCode = value.first),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        EditorSection(
          title: l10n.sizeTitle,
          error: editorFieldError(l10n, state, EditorStep.size, 'size_value_id'),
          child: system.code == 'waist_length'
              ? _waistLength(system, state, viewModel)
              : _chips(system, state, viewModel),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.straighten_rounded),
            label: Text(l10n.sizeGuide),
            onPressed: () => showSizeGuide(context, state.lookups!.sizeSystems),
          ),
        ),
      ],
    );
  }

  Widget _chips(SizeSystem system, ListingEditorState state, ListingEditorViewModel viewModel) =>
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final value in system.values)
            ChoiceChip(
              label: Text(value.label),
              selected: state.draft.sizeValueId == value.id,
              onSelected: (_) => viewModel.update((d) => d.copyWith(sizeValueId: value.id)),
            ),
        ],
      );

  Widget _waistLength(
    SizeSystem system,
    ListingEditorState state,
    ListingEditorViewModel viewModel,
  ) {
    final l10n = context.l10n;
    final selected = system.values.where((v) => v.id == state.draft.sizeValueId).firstOrNull;
    final waists = <String>{for (final v in system.values) v.value.split('-').first}.toList();
    final waist = _waist ?? selected?.value.split('-').first ?? waists.first;
    final lengths = system.values.where((v) => v.value.startsWith('$waist-'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.waist, style: context.textStyles.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final w in waists)
              ChoiceChip(
                label: Text(w),
                selected: w == waist,
                onSelected: (_) => setState(() => _waist = w),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.length, style: context.textStyles.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final v in lengths)
              ChoiceChip(
                label: Text(v.value.split('-').last),
                selected: state.draft.sizeValueId == v.id,
                onSelected: (_) => viewModel.update((d) => d.copyWith(sizeValueId: v.id)),
              ),
          ],
        ),
      ],
    );
  }
}
