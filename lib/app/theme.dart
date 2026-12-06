import 'package:flutter/material.dart';

/// LifeOS application theme.
///
/// Kept deliberately simple for the MVP: a single light theme built from
/// Material 3 defaults, matching the "simple and practical" product
/// principle.
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorSchemeSeed: Colors.teal,
    brightness: Brightness.light,
  );
}
