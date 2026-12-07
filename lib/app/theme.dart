import 'package:flutter/material.dart';

import '../shared/theme/app_spacing.dart';

/// LifeOS application theme (1.0 spec, section 3).
///
/// Calm and minimal: Material 3 defaults from one teal seed, light and dark,
/// flat cards and the shared [AppSpacing] scale. No custom design system.
ThemeData buildAppTheme([Brightness brightness = Brightness.light]) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: Colors.teal,
    brightness: brightness,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    cardTheme: CardThemeData(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    appBarTheme: const AppBarTheme(centerTitle: false),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
