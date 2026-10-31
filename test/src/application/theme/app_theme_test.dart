import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/theme/app_theme.dart';

/// WCAG relative-luminance contrast ratio.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    group('$name theme', () {
      test('uses Material 3 with the matching brightness', () {
        expect(theme.useMaterial3, isTrue);
        expect(
          theme.colorScheme.brightness,
          name == 'light' ? Brightness.light : Brightness.dark,
        );
      });

      test('text pairs clear WCAG AA (4.5:1)', () {
        final c = theme.colorScheme;
        for (final (fg, bg) in [
          (c.onSurface, c.surface),
          (c.onSurfaceVariant, c.surface),
          (c.onSurface, theme.scaffoldBackgroundColor),
          (c.onSurfaceVariant, theme.scaffoldBackgroundColor),
          (c.onPrimary, c.primary),
          (c.onPrimaryContainer, c.primaryContainer),
          (c.onTertiaryContainer, c.tertiaryContainer),
          (c.error, c.surface),
        ]) {
          expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5));
        }
      });

      test('icon buttons keep a 48dp minimum tap target', () {
        final size = theme.iconButtonTheme.style?.minimumSize?.resolve({});
        expect(size, const Size(48, 48));
      });
    });
  }
}
