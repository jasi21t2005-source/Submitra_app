import 'package:flutter/material.dart';

class ThemePreference extends InheritedWidget {
  const ThemePreference({
    super.key,
    required this.mode,
    required this.setMode,
    required super.child,
  });

  final ThemeMode mode;
  final Future<void> Function(ThemeMode) setMode;

  static ThemePreference of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemePreference>()!;

  @override
  bool updateShouldNotify(ThemePreference oldWidget) => mode != oldWidget.mode;
}
