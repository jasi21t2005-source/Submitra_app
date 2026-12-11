import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:store_readiness_kit/app.dart';
import 'package:store_readiness_kit/core/router.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('submitra_theme_test_');
    Hive.init(directory.path);
    await Hive.openBox('settings');
    router.go('/home');
  });

  tearDown(() async {
    await Hive.deleteBoxFromDisk('settings');
    await directory.delete();
  });

  testWidgets('Theme follows the selected mode and restores it from disk', (
    tester,
  ) async {
    final platform = tester.binding.platformDispatcher;
    platform.platformBrightnessTestValue = Brightness.dark;
    addTearDown(platform.clearPlatformBrightnessTestValue);

    Brightness brightnessOf(String title) =>
        Theme.of(tester.element(find.text(title))).brightness;

    Future<void> chooseMode(String label) async {
      await tester.runAsync(() async {
        await tester.tap(find.text(label));
        await Hive.box('settings').flush();
      });
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const SubmitraApp());
    await tester.pumpAndSettle();
    expect(brightnessOf('Departures'), Brightness.dark);
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();

    await chooseMode('Light');
    expect(brightnessOf('Settings'), Brightness.light);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(brightnessOf('Departures'), Brightness.light);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      await Hive.box('settings').close();
      await Hive.openBox('settings');
    });
    await tester.pumpWidget(const SubmitraApp());
    await tester.pumpAndSettle();
    expect(brightnessOf('Departures'), Brightness.light);

    platform.platformBrightnessTestValue = Brightness.light;
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await chooseMode('Dark');
    expect(brightnessOf('Settings'), Brightness.dark);

    await chooseMode('System');
    expect(brightnessOf('Settings'), Brightness.light);
    platform.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightnessOf('Settings'), Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}
