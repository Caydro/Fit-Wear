import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/l10n/label_helpers.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_text_field.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/editor_common.dart';
import 'package:fit_wear/features/listing/ui/widgets/listing_labels.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Step 2: what it is. Title, who it's for, type, brand, material, colour,
/// condition, style tags and optional measurements.
class DetailsStep extends StatelessWidget {
  const DetailsStep({super.key});

  static const _measurementKeys = ['chest', 'waist', 'length', 'sleeve', 'inseam', 'foot_length'];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<ListingEditorViewModel>().state;
    final viewModel = context.read<ListingEditorViewModel>();
    final draft = state.draft;
    final lookups = state.lookups!;
    String? error(String field) => editorFieldError(l10n, state, EditorStep.details, field);
    final otherMaterialId = lookups.materials.where((m) => m.slug == 'other').firstOrNull?.id;

    return ListView(
      padding: context.pagePadding(),
      children: [
        AppTextField(
          label: l10n.itemTitleLabel,
          hint: l10n.itemTitleHint,
          initialValue: draft.title,
          maxLength: 80,
          onChanged: (v) => viewModel.update((d) => d.copyWith(title: v)),
          errorText: error('title'),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.itemDescriptionLabel,
          hint: l10n.itemDescriptionHint,
          initialValue: draft.description,
          maxLength: 1000,
          maxLines: 5,
          onChanged: (v) => viewModel.update((d) => d.copyWith(description: v)),
          errorText: error('description'),
        ),
        const SizedBox(height: AppSpacing.md),
        EditorSection(
          title: l10n.audienceTitle,
          error: error('audience'),
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final audience in Audiences.all)
                ChoiceChip(
                  label: Text(audienceLabel(l10n, audience)),
                  selected: draft.audience == audience,
                  onSelected: (_) => viewModel.update((d) => d.copyWith(audience: audience)),
                ),
            ],
          ),
        ),
        EditorSection(
          title: l10n.categoryTitle,
          error: error('category_id'),
          child: Card(
            child: ListTile(
              leading: Icon(Icons.category_outlined, color: context.colors.primary),
              title: Text(state.type?.name ?? l10n.chooseCategory),
              subtitle: state.type == null
                  ? null
                  : Text(lookups.parentOf(state.type!.id)?.name ?? ''),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pickCategory(context, viewModel, lookups, draft.audience),
            ),
          ),
        ),
        EditorSection(
          title: l10n.brandTitle,
          error: error('brand_id') ?? error('brand_other'),
          child: _BrandField(state: state),
        ),
        EditorSection(
          title: l10n.materialTitle,
          hint: l10n.chooseUpTo(5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final material in lookups.materials)
                    FilterChip(
                      label: Text(material.name),
                      selected: draft.materialIds.contains(material.id),
                      onSelected: (on) => viewModel.update(
                        (d) => d.copyWith(
                          materialIds: _toggle(d.materialIds, material.id, on, max: 5),
                        ),
                      ),
                    ),
                ],
              ),
              if (otherMaterialId != null && draft.materialIds.contains(otherMaterialId)) ...[
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.otherMaterialLabel,
                  initialValue: draft.materialOther,
                  maxLength: 60,
                  onChanged: (v) => viewModel.update((d) => d.copyWith(materialOther: v)),
                ),
              ],
            ],
          ),
        ),
        EditorSection(
          title: l10n.colourTitle,
          hint: l10n.chooseUpTo(3),
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final color in lookups.colors)
                FilterChip(
                  avatar: _Swatch(color: color),
                  label: Text(color.name),
                  selected: draft.colorIds.contains(color.id),
                  onSelected: (on) => viewModel.update(
                    (d) => d.copyWith(colorIds: _toggle(d.colorIds, color.id, on, max: 3)),
                  ),
                ),
            ],
          ),
        ),
        EditorSection(
          title: l10n.conditionTitle,
          error: error('condition'),
          child: Column(
            children: [
              for (final condition in ItemCondition.values)
                ChoiceCard(
                  title: conditionLabel(l10n, condition),
                  subtitle: conditionHelp(l10n, condition),
                  selected: draft.condition == condition,
                  onTap: () => viewModel.update((d) => d.copyWith(condition: condition)),
                ),
            ],
          ),
        ),
        EditorSection(
          title: l10n.styleTitle,
          hint: l10n.optional,
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final tag in lookups.tags)
                FilterChip(
                  label: Text(tag.name),
                  selected: draft.tagIds.contains(tag.id),
                  onSelected: (on) => viewModel.update(
                    (d) => d.copyWith(tagIds: _toggle(d.tagIds, tag.id, on, max: 6)),
                  ),
                ),
            ],
          ),
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(l10n.measurementsTitle, style: context.textStyles.titleMedium),
          subtitle: Text(l10n.measurementsHint),
          children: [
            for (final key in _measurementKeys)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppTextField(
                  label: _measurementLabel(l10n, key),
                  hint: l10n.centimetres,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  initialValue: draft.measurements[key] == null
                      ? ''
                      : (draft.measurements[key]! / 10).toString(),
                  onChanged: (v) => viewModel.update((d) {
                    final cm = double.tryParse(v.replaceAll(',', '.'));
                    final next = {...d.measurements};
                    cm == null || cm <= 0 ? next.remove(key) : next[key] = (cm * 10).round();
                    return d.copyWith(measurements: next);
                  }),
                ),
              ),
          ],
        ),
      ],
    );
  }

  static List<int> _toggle(List<int> ids, int id, bool on, {required int max}) {
    if (!on) return ids.where((e) => e != id).toList();
    if (ids.contains(id) || ids.length >= max) return ids;
    return [...ids, id];
  }

  static String _measurementLabel(AppLocalizations l10n, String key) => switch (key) {
    'chest' => l10n.measureChest,
    'waist' => l10n.measureWaist,
    'length' => l10n.measureLength,
    'sleeve' => l10n.measureSleeve,
    'inseam' => l10n.measureInseam,
    _ => l10n.measureFootLength,
  };

  Future<void> _pickCategory(
    BuildContext context,
    ListingEditorViewModel viewModel,
    ListingLookups lookups,
    String? audience,
  ) async {
    final l10n = context.l10n;
    final type = await showModalBottomSheet<CategoryNode>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (context, controller) => ListView(
          controller: controller,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(l10n.chooseCategory, style: context.textStyles.titleLarge),
            ),
            for (final parent in lookups.categories)
              if (audience == null || parent.audiences.contains(audience))
                ExpansionTile(
                  title: Text(parent.name),
                  children: [
                    for (final child in parent.children)
                      if (audience == null || child.audiences.contains(audience))
                        ListTile(
                          contentPadding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.xl,
                            end: AppSpacing.md,
                          ),
                          title: Text(child.name),
                          onTap: () => Navigator.pop(sheet, child),
                        ),
                  ],
                ),
          ],
        ),
      ),
    );
    if (type != null) viewModel.typeSelected(type);
  }
}

/// A dot of the colour to choose.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  final ColorOption color;

  @override
  Widget build(BuildContext context) {
    final value = int.tryParse(color.hex.replaceFirst('#', 'FF'), radix: 16) ?? 0xFFFFFFFF;
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.slug == 'multicolor' ? null : Color(value),
        gradient: color.slug == 'multicolor'
            ? const SweepGradient(
                colors: [Colors.red, Colors.yellow, Colors.green, Colors.blue, Colors.red],
              )
            : null,
        border: Border.all(color: context.colors.outlineVariant),
      ),
    );
  }
}

/// Brand search with "use what I typed" for brands that aren't listed.
class _BrandField extends StatefulWidget {
  const _BrandField({required this.state});

  final ListingEditorState state;

  @override
  State<_BrandField> createState() => _BrandFieldState();
}

class _BrandFieldState extends State<_BrandField> {
  late final _controller = TextEditingController(
    text: widget.state.draft.brandName ?? widget.state.draft.brandOther,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final viewModel = context.read<ListingEditorViewModel>();
    final typed = _controller.text.trim();
    final showList = typed.length >= 2 && state.draft.brandId == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: l10n.brandHint,
            prefixIcon: const Icon(Icons.sell_outlined),
            suffixIcon: state.isSearchingBrands
                ? const Padding(padding: EdgeInsets.all(AppSpacing.sm), child: FwLoader.small())
                : (typed.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.clear,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _controller.clear();
                            viewModel
                              ..update((d) => d.copyWith(clearBrand: true, brandOther: ''))
                              ..searchBrands('');
                            setState(() {});
                          },
                        )),
          ),
          onChanged: (value) {
            viewModel
              ..update((d) => d.copyWith(clearBrand: true, brandOther: value))
              ..searchBrands(value);
            setState(() {});
          },
        ),
        if (state.draft.brandId != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(l10n.brandSelected, style: context.textStyles.bodySmall),
          ),
        if (showList) ...[
          for (final brand in state.brandSuggestions)
            ListTile(
              dense: true,
              leading: const Icon(Icons.sell_outlined),
              title: Text(brand.name),
              trailing: brand.isLocal ? Chip(label: Text(l10n.localBrand)) : null,
              onTap: () {
                _controller.text = brand.name;
                viewModel
                  ..update(
                    (d) => d.copyWith(brandId: brand.id, brandName: brand.name, brandOther: ''),
                  )
                  ..searchBrands('');
                FocusScope.of(context).unfocus();
                setState(() {});
              },
            ),
          if (!state.isSearchingBrands &&
              !state.brandSuggestions.any((b) => b.name.toLowerCase() == typed.toLowerCase()))
            ListTile(
              dense: true,
              leading: const Icon(Icons.add_rounded),
              title: Text(l10n.useBrandAsTyped(typed)),
              onTap: () {
                viewModel.searchBrands('');
                FocusScope.of(context).unfocus();
              },
            ),
        ],
      ],
    );
  }
}
