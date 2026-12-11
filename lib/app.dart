import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'core/router.dart';
import 'core/theme/submitra_theme.dart';
import 'core/theme/theme_preference.dart';

/// The root widget that sets up the app with router and theme.
class SubmitraApp extends StatefulWidget {
  const SubmitraApp({super.key});

  @override
  State<SubmitraApp> createState() => _SubmitraAppState();
}

class _SubmitraAppState extends State<SubmitraApp> {
  static const _themeModeKey = 'themeMode';
  late final Box<dynamic>? _settings;
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _settings = Hive.isBoxOpen('settings') ? Hive.box('settings') : null;
    _themeMode = switch (_settings?.get(_themeModeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    await _settings?.put(_themeModeKey, mode.name);
    if (mounted) setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return ThemePreference(
      mode: _themeMode,
      setMode: _setThemeMode,
      child: MaterialApp.router(
        title: 'Submitra',
        theme: SubmitraTheme.light(),
        darkTheme: SubmitraTheme.dark(),
        themeMode: _themeMode,
        routerConfig: router,
        builder: (context, child) => _buildMaterial(context, child),
      ),
    );
  }

  Widget _buildMaterial(BuildContext context, Widget? child) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        alwaysUse24HourFormat: true,
      ),
      child: child!,
    );
  }
}
