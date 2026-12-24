import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:material_ui/material_ui.dart';

/// S20: conversion tables. Clothes: letter vs EU number (a common guide; brands
/// differ). Shoes: EU vs approximate UK/US from the API.
Future<void> showSizeGuide(BuildContext context, List<SizeSystem> systems) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        builder: (context, controller) => _SizeGuide(systems: systems, controller: controller),
      ),
    );

/// How the size systems compare.
class _SizeGuide extends StatelessWidget {
  const _SizeGuide({required this.systems, required this.controller});

  final List<SizeSystem> systems;
  final ScrollController controller;

  /// Letter -> typical EU clothing number (women's sizing, which also guides men's tops).
  static const _letterToEu = {
    'XS': '34',
    'S': '36',
    'M': '38',
    'L': '40',
    'XL': '42',
    'XXL': '44',
    '3XL': '46',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shoes = systems.where((s) => s.code == 'shoe_eu').firstOrNull;
    final adultShoes =
        shoes?.values.where((v) => v.conversions != null && !v.value.contains('.')).toList() ?? [];
    return ListView(
      controller: controller,
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(l10n.sizeGuide, style: context.textStyles.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.sizeGuideNote,
          style: context.textStyles.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.clothes, style: context.textStyles.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        _table(
          context,
          [l10n.letterSize, l10n.euSize],
          [
            for (final entry in _letterToEu.entries) [entry.key, entry.value],
          ],
        ),
        if (adultShoes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.shoes, style: context.textStyles.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          _table(
            context,
            ['EU', 'UK', l10n.usMen, l10n.usWomen],
            [
              for (final v in adultShoes)
                [
                  v.value,
                  _num(v.conversions!['uk']),
                  _num(v.conversions!['us_men']),
                  _num(v.conversions!['us_women']),
                ],
            ],
          ),
        ],
      ],
    );
  }

  static String _num(num? value) {
    if (value == null) return '';
    return value == value.roundToDouble() ? value.toInt().toString() : value.toString();
  }

  Widget _table(BuildContext context, List<String> header, List<List<String>> rows) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: Table(
          border: TableBorder.all(
            color: context.colors.outlineVariant,
            borderRadius: BorderRadius.circular(AppRadii.input),
          ),
          children: [
            TableRow(
              decoration: BoxDecoration(color: context.colors.surfaceContainerHigh),
              children: [for (final h in header) _cell(context, h, bold: true)],
            ),
            for (final row in rows) TableRow(children: [for (final c in row) _cell(context, c)]),
          ],
        ),
      );

  Widget _cell(BuildContext context, String text, {bool bold = false}) => Padding(
    padding: const EdgeInsets.all(AppSpacing.xs),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: bold ? context.textStyles.labelLarge : context.textStyles.bodyMedium,
    ),
  );
}
