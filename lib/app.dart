import 'package:flutter/material.dart';
import 'core/router.dart';
import 'core/theme/submitra_theme.dart';

/// The root widget that sets up the app with router and theme.
class SubmitraApp extends StatelessWidget {
  const SubmitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Submitra',
      theme: SubmitraTheme.light(),
      darkTheme: SubmitraTheme.dark(),
      themeMode: ThemeMode.system,
      routerDelegate: router.routerDelegate,
      routeInformationParser: router.routeInformationParser,
      routeInformationProvider: router.routeInformationProvider,
      builder: (context, child) => _buildMaterial(context, child),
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
