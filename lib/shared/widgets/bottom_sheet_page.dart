import 'package:flutter/material.dart';

/// A router page shown as a modal bottom sheet, so a sheet can be opened by
/// route (for example `/capture`) from any feature without importing it.
class BottomSheetPage<T> extends Page<T> {
  const BottomSheetPage({required this.child, super.key});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => ModalBottomSheetRoute<T>(
    settings: this,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => child,
  );
}
