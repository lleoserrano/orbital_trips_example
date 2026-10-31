import 'package:flutter/material.dart';

import 'app_spacing.dart';

/// Centralized `ThemeData` for the app. Widgets must read colors and text
/// styles from `Theme.of(context)` instead of hardcoding them.
///
/// Palette: a deep harbor teal for primary actions on a cool fog background,
/// with a muted runway amber reserved for the tertiary role. Every text pair
/// clears WCAG AA (4.5:1) in both brightnesses.
abstract final class AppTheme {
  static ThemeData get light => _theme(_lightColors, _lightScaffoldBackground);

  static ThemeData get dark => _theme(_darkColors, _darkScaffoldBackground);

  static const _lightScaffoldBackground = Color(0xFFF3F6F6);
  static const _darkScaffoldBackground = Color(0xFF0C181D);

  static const _lightColors = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0B4F5C),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFCDE8E6),
    onPrimaryContainer: Color(0xFF06323A),
    secondary: Color(0xFF3E5F66),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDCE7E9),
    onSecondaryContainer: Color(0xFF1A3136),
    tertiary: Color(0xFF7A4F00),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFDFA6),
    onTertiaryContainer: Color(0xFF2B1A00),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F2328),
    surfaceContainerHighest: Color(0xFFE4ECED),
    onSurfaceVariant: Color(0xFF4A5F64),
    outline: Color(0xFF8A9DA1),
    outlineVariant: Color(0xFFD3DEE0),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF0F2328),
    onInverseSurface: Color(0xFFE9F1F2),
    inversePrimary: Color(0xFF7FD0D0),
  );

  static const _darkColors = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF7FD0D0),
    onPrimary: Color(0xFF00363D),
    primaryContainer: Color(0xFF0E4A55),
    onPrimaryContainer: Color(0xFFCDEFF0),
    secondary: Color(0xFFB3CBD0),
    onSecondary: Color(0xFF1E3439),
    secondaryContainer: Color(0xFF2A4247),
    onSecondaryContainer: Color(0xFFD5E8EB),
    tertiary: Color(0xFFF5C26B),
    onTertiary: Color(0xFF412D00),
    tertiaryContainer: Color(0xFF5D4100),
    onTertiaryContainer: Color(0xFFFFDFA6),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF13232A),
    onSurface: Color(0xFFE3ECEE),
    surfaceContainerHighest: Color(0xFF223439),
    onSurfaceVariant: Color(0xFFA9BCC0),
    outline: Color(0xFF6F8489),
    outlineVariant: Color(0xFF2E4348),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE3ECEE),
    onInverseSurface: Color(0xFF13232A),
    inversePrimary: Color(0xFF0B4F5C),
  );

  static ThemeData _theme(ColorScheme colorScheme, Color scaffoldBackground) {
    final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.sm),
    );
    return base.copyWith(
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: base.textTheme.copyWith(
        displaySmall: base.textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
          height: 1.1,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.5),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.5),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      listTileTheme: const ListTileThemeData(
        minVerticalPadding: AppSpacing.sm,
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
    );
  }
}
