import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
      data: const MediaQueryData(
        alwaysUse24HourFormat: true,
      ),
      child: child!,
    );
  }
}