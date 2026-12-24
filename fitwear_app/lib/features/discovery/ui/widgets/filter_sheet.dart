import 'dart:async';

import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/l10n/label_helpers.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/utils/money_format.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/ui/view_models/filter_sheet_view_model.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/listing_labels.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the filters; returns the applied filters, or null when dismissed.
Future<SearchFilters?> showFilterSheet(
  BuildContext context, {
  required FilterSheetViewModel Function() create,
  required bool isSignedIn,
}) => showModalBottomSheet<SearchFilters>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => BlocProvider(
    create: (_) {
      final viewModel = create();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: FilterSheet(isSignedIn: isSignedIn),
  ),
);

/// S12: every filter in one scrolling sheet with a live "Show N items" button.
class FilterSheet extends StatelessWidget {
  const FilterSheet({required this.isSignedIn, super.key});

  final bool isSignedIn;

  /// Prices are typed in whole pounds and sent in minor units.
  static const _minorPerMajor = 100;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      builder: (context, scroll) => BlocBuilder<FilterSheetViewModel, FilterSheetState>(
        builder: (context, state) {
          final viewModel = context.read<FilterSheetViewModel>();
          final draft = state.draft;
          final lookups = state.lookups;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(child: Text(l10n.filters, style: context.textStyles.titleLarge)),
                    TextButton(onPressed: viewModel.reset, child: Text(l10n.reset)),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scroll,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  children: [
                    if (state.lookupsStatus == LoadStatus.loading)
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Center(child: FwLoader()),
                      ),
                    if (state.lookupsStatus == LoadStatus.failure)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                        child: Row(
                          children: [
                            Expanded(child: Text(l10n.filtersLoadFailed)),
                            TextButton(onPressed: viewModel.load, child: Text(l10n.retry)),
                          ],
                        ),
                      ),
                    if (lookups != null) ...[
                      _Section(
                        title: l10n.filterCategory,
                        child: _CategoryPicker(
                          categories: lookups.categories,
                          selectedId: draft.categoryId,
                          onChanged: (node) => viewModel.update(
                            (d) => node == null
                                ? d.copyWith(clearCategory: true, sizeValueIds: const {})
                                : d.copyWith(
                                    categoryId: node.id,
                                    categoryName: node.name,
                                    sizeValueIds: const {},
                                  ),
                          ),
                        ),
                      ),
                    ],
                    _Section(
                      title: l10n.filterAudience,
                      child: _Chips<String>(
                        values: const ['women', 'men', 'unisex', 'girls', 'boys', 'baby'],
                        selected: draft.audiences,
                        label: (a) => audienceLabel(l10n, a),
                        onChanged: (set) => viewModel.update((d) => d.copyWith(audiences: set)),
                      ),
                    ),
                    if (lookups != null)
                      _Section(
                        title: l10n.filterSize,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isSignedIn)
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.filterMySizes),
                                value: draft.mySizes,
                                onChanged: (on) => viewModel.update((d) => d.copyWith(mySizes: on)),
                              ),
                            for (final system in state.sizeSystems) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.xs,
                                  bottom: AppSpacing.xxs,
                                ),
                                child: Text(system.name, style: context.textStyles.labelMedium),
                              ),
                              _Chips<int>(
                                values: [for (final v in system.values) v.id],
                                selected: draft.sizeValueIds,
                                label: (id) => system.values.firstWhere((v) => v.id == id).label,
                                onChanged: (set) =>
                                    viewModel.update((d) => d.copyWith(sizeValueIds: set)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    _Section(
                      title: l10n.filterDeal,
                      child: _Chips<DealType>(
                        values: DealType.values,
                        selected: draft.dealTypes,
                        label: (t) => dealTypeLabel(l10n, t),
                        onChanged: (set) => viewModel.update((d) => d.copyWith(dealTypes: set)),
                      ),
                    ),
                    _Section(
                      title: l10n.filterPrice,
                      child: _PriceRange(
                        minMinor: draft.priceMinMinor,
                        maxMinor: draft.priceMaxMinor,
                        minorPerMajor: _minorPerMajor,
                        onChanged: (min, max) => viewModel.update(
                          (d) => d
                              .copyWith(clearPrice: true)
                              .copyWith(priceMinMinor: min, priceMaxMinor: max),
                        ),
                      ),
                    ),
                    _Section(
                      title: l10n.filterCondition,
                      child: _Chips<ItemCondition>(
                        values: ItemCondition.values,
                        selected: draft.conditions,
                        label: (c) => conditionLabel(l10n, c),
                        onChanged: (set) => viewModel.update((d) => d.copyWith(conditions: set)),
                      ),
                    ),
                    _Section(
                      title: l10n.filterDistance,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          ChoiceChip(
                            label: Text(l10n.areaEverywhere),
                            selected: draft.radiusKm == null,
                            onSelected: (_) =>
                                viewModel.update((d) => d.copyWith(clearDistance: true)),
                          ),
                          for (final km in DiscoveryConfig.radiusOptions)
                            ChoiceChip(
                              label: Text(l10n.distanceWithin(km)),
                              selected: draft.radiusKm == km.toDouble(),
                              onSelected: (_) => viewModel.update(
                                (d) => d
                                    .copyWith(clearDistance: true)
                                    .copyWith(radiusKm: km.toDouble()),
                              ),
                            ),
                        ],
                      ),
                    ),
                    _Section(
                      title: l10n.filterDelivery,
                      child: _Chips<DeliveryFilter>(
                        values: DeliveryFilter.values,
                        selected: {?draft.delivery},
                        single: true,
                        label: (d) => d == DeliveryFilter.meetup
                            ? l10n.deliveryMeetup
                            : l10n.deliveryShipping,
                        onChanged: (set) => viewModel.update(
                          (d) => set.isEmpty
                              ? d.copyWith(clearDelivery: true)
                              : d.copyWith(delivery: set.first),
                        ),
                      ),
                    ),
                    if (lookups != null) ...[
                      _Section(
                        title: l10n.filterColor,
                        child: _ColorChips(
                          colors: lookups.colors,
                          selected: draft.colorIds,
                          onChanged: (set) => viewModel.update((d) => d.copyWith(colorIds: set)),
                        ),
                      ),
                      _Section(
                        title: l10n.filterMaterial,
                        child: _Chips<int>(
                          values: [for (final m in lookups.materials) m.id],
                          selected: draft.materialIds,
                          label: (id) => lookups.materials.firstWhere((m) => m.id == id).name,
                          onChanged: (set) => viewModel.update((d) => d.copyWith(materialIds: set)),
                        ),
                      ),
                    ],
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.filterLocalBrands),
                      value: draft.localBrandsOnly,
                      onChanged: (on) => viewModel.update((d) => d.copyWith(localBrandsOnly: on)),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: AppButton(
                    label: state.count == null
                        ? l10n.showResults
                        : l10n.showResultsCount(state.count!),
                    isLoading: state.isCounting && state.count == null,
                    onPressed: () => Navigator.pop(context, draft),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A titled group of filters.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: context.textStyles.titleSmall)),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    ),
  );
}

/// Choices as chips; one or several can be on.
class _Chips<T> extends StatelessWidget {
  const _Chips({
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.single = false,
  });

  final List<T> values;
  final Set<T> selected;
  final String Function(T value) label;
  final ValueChanged<Set<T>> onChanged;
  final bool single;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final value in values)
        FilterChip(
          label: Text(label(value)),
          selected: selected.contains(value),
          onSelected: (on) {
            if (single) {
              onChanged(on ? {value} : <T>{});
            } else {
              onChanged(on ? {...selected, value} : ({...selected}..remove(value)));
            }
          },
        ),
    ],
  );
}

/// Colours as chips with a dot of the shade.
class _ColorChips extends StatelessWidget {
  const _ColorChips({required this.colors, required this.selected, required this.onChanged});

  final List<ColorOption> colors;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  static const double _swatch = 16;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final color in colors)
        FilterChip(
          avatar: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(int.parse('FF${color.hex.replaceFirst('#', '')}', radix: 16)),
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.outline),
            ),
            child: const SizedBox.square(dimension: _swatch),
          ),
          label: Text(color.name),
          selected: selected.contains(color.id),
          onSelected: (on) =>
              onChanged(on ? {...selected, color.id} : ({...selected}..remove(color.id))),
        ),
    ],
  );
}

/// First the main category, then what is inside it.
class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.categories,
    required this.selectedId,
    required this.onChanged,
  });

  final List<CategoryNode> categories;
  final int? selectedId;
  final ValueChanged<CategoryNode?> onChanged;

  @override
  Widget build(BuildContext context) {
    CategoryNode? parent;
    for (final p in categories) {
      if (p.id == selectedId || p.children.any((c) => c.id == selectedId)) parent = p;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            ChoiceChip(
              label: Text(context.l10n.searchEverything),
              selected: selectedId == null,
              onSelected: (_) => onChanged(null),
            ),
            for (final p in categories)
              ChoiceChip(
                label: Text(p.name),
                selected: parent?.id == p.id,
                onSelected: (_) => onChanged(p),
              ),
          ],
        ),
        if (parent != null && parent.children.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final child in parent.children)
                FilterChip(
                  label: Text(child.name),
                  selected: child.id == selectedId,
                  onSelected: (on) => onChanged(on ? child : parent),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Lowest and highest price.
class _PriceRange extends StatefulWidget {
  const _PriceRange({
    required this.minMinor,
    required this.maxMinor,
    required this.minorPerMajor,
    required this.onChanged,
  });

  final int? minMinor;
  final int? maxMinor;
  final int minorPerMajor;
  final void Function(int? min, int? max) onChanged;

  @override
  State<_PriceRange> createState() => _PriceRangeState();
}

class _PriceRangeState extends State<_PriceRange> {
  late final _min = TextEditingController(text: _major(widget.minMinor));
  late final _max = TextEditingController(text: _major(widget.maxMinor));

  String _major(int? minor) => minor == null ? '' : '${minor ~/ widget.minorPerMajor}';

  // Accepts Arabic digits and decimals, like every money field in the app.
  int? _minor(String text) => parseMoneyInput(text);

  @override
  void didUpdateWidget(_PriceRange old) {
    super.didUpdateWidget(old);
    // "Reset" clears the fields.
    if (widget.minMinor == null && _minor(_min.text) != null) _min.clear();
    if (widget.maxMinor == null && _minor(_max.text) != null) _max.clear();
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _changed(String _) => widget.onChanged(_minor(_min.text), _minor(_max.text));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    InputDecoration decoration(String label) => InputDecoration(labelText: label, isDense: true);
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _min,
            decoration: decoration(l10n.filterPriceMin),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            onChanged: _changed,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: TextField(
            controller: _max,
            decoration: decoration(l10n.filterPriceMax),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onChanged: _changed,
          ),
        ),
      ],
    );
  }
}
