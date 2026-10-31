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
  for (final (name, theme, primary, scaffold) in [
    ('light', AppTheme.light, const Color(0xFF0B4F5C), const Color(0xFFF3F6F6)),
    ('dark', AppTheme.dark, const Color(0xFF7FD0D0), const Color(0xFF0C181D)),
  ]) {
    group('$name theme', () {
      test('uses harbor teal brand colors and Material 3 typography', () {
        expect(theme.useMaterial3, isTrue);
        expect(theme.colorScheme.primary, primary);
        expect(theme.scaffoldBackgroundColor, scaffold);
        expect(theme.textTheme.displaySmall?.fontWeight, FontWeight.w700);
        expect(
          theme.filledButtonTheme.style?.minimumSize?.resolve({}),
          const Size.fromHeight(52),
        );
        expect(theme.appBarTheme.elevation, 0);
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
