import 'dart:math' as math;

import 'package:fit_wear/core/theme/app_color_schemes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Fails the build if a theme change breaks WCAG AA text contrast (4.5:1).
void main() {
  for (final (name, scheme) in [('light', AppColorSchemes.light), ('dark', AppColorSchemes.dark)]) {
    group('$name scheme', () {
      final pairs = {
        'onPrimary/primary': (scheme.onPrimary, scheme.primary),
        'onSecondary/secondary': (scheme.onSecondary, scheme.secondary),
        'onPrimaryContainer/primaryContainer': (scheme.onPrimaryContainer, scheme.primaryContainer),
        'onSecondaryContainer/secondaryContainer': (
          scheme.onSecondaryContainer,
          scheme.secondaryContainer,
        ),
        'onSurface/surface': (scheme.onSurface, scheme.surface),
        'onSurfaceVariant/surface': (scheme.onSurfaceVariant, scheme.surface),
        'onSurface/surfaceContainerLowest': (scheme.onSurface, scheme.surfaceContainerLowest),
        'onSurfaceVariant/surfaceContainerLowest': (
          scheme.onSurfaceVariant,
          scheme.surfaceContainerLowest,
        ),
        'primary/surface': (scheme.primary, scheme.surface),
        'onError/error': (scheme.onError, scheme.error),
      };
      for (final MapEntry(key: label, value: (foreground, background)) in pairs.entries) {
        test('$label passes AA', () {
          expect(_contrast(foreground, background), greaterThanOrEqualTo(4.5));
        });
      }
    });
  }
}
