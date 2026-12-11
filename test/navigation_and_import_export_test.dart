import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:store_readiness_kit/app.dart';
import 'package:store_readiness_kit/core/router.dart';
import 'package:store_readiness_kit/core/widgets/primary_button.dart';
import 'package:store_readiness_kit/data/models/data_practice.dart';
import 'package:store_readiness_kit/data/models/permission_entry.dart';
import 'package:store_readiness_kit/data/models/project.dart';
import 'package:store_readiness_kit/data/repositories/project_repository.dart';

void main() {
  setUp(() async {
    await ProjectRepository.instance.clearAll();
    router.go('/home');
  });

  testWidgets(
    'Navigating to Settings, Legal screens, and Decoder and going back does not crash',
    (WidgetTester tester) async {
      await tester.pumpWidget(const SubmitraApp());
      await tester.pumpAndSettle();

      expect(find.text('Departures'), findsOneWidget);

      // Home -> Decoder -> Back
      await tester.tap(find.byIcon(Icons.document_scanner_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Rejection Decoder'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Departures'), findsOneWidget);

      // Home -> Settings -> Privacy Policy -> Back -> Disclaimer -> Back -> Back
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Privacy Policy'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Privacy Policy'));
      await tester.pumpAndSettle();
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Information stored on your device'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Policy updates and contact'),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('jasi21t2005@gmail.com'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Disclaimer'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Disclaimer'));
      await tester.pumpAndSettle();
      expect(find.text('Disclaimer'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Departures'), findsOneWidget);
    },
  );

  testWidgets(
    'Settings Export (empty) and Import screens work without exceptions',
    (WidgetTester tester) async {
      await tester.pumpWidget(const SubmitraApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();

      // Tap Export when there are no projects
      await tester.tap(find.text('Export all projects'));
      await tester.pumpAndSettle();
      expect(find.text('No projects to export yet.'), findsOneWidget);

      // Tap Import -> navigates to ImportProjectsScreen cleanly
      await tester.tap(find.text('Import projects'));
      await tester.pumpAndSettle();
      final importButton = find.widgetWithText(
        PrimaryButton,
        'Import projects',
      );
      expect(importButton, findsOneWidget);

      await tester.enterText(find.byType(TextField), 'not json');
      await tester.tap(importButton);
      await tester.pumpAndSettle();
      expect(find.textContaining('Invalid JSON format'), findsOneWidget);
      expect(ProjectRepository.instance.getAll(), isEmpty);

      const backup =
          '{"projects":[{"name":"My iOS App","bundleId":"com.example.ios","stores":{"appStore":true}}]}';
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        return call.method == 'Clipboard.getData' ? {'text': backup} : null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        backup,
      );
      expect(find.textContaining('Invalid JSON format'), findsNothing);
      await tester.tap(importButton);
      await tester.pumpAndSettle();

      // Should pop back to Settings and have saved the project
      expect(find.text('Settings'), findsOneWidget);
      expect(ProjectRepository.instance.getAll().length, 1);

      // Back to Home -> project should be visible
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('My iOS App'), findsOneWidget);
    },
  );

  testWidgets('Export falls back to clipboard if the share sheet fails', (
    tester,
  ) async {
    await ProjectRepository.instance.importFromJson('{"name":"Backup App"}');
    const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
    final messenger = tester.binding.defaultBinaryMessenger;
    String? sharedText;
    String? copiedText;
    messenger.setMockMethodCallHandler(shareChannel, (call) async {
      expect(call.method, 'share');
      expect(call.arguments['originWidth'], greaterThan(0));
      sharedText = call.arguments['text'] as String;
      throw PlatformException(code: 'share-unavailable');
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copiedText = call.arguments['text'] as String;
      }
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(shareChannel, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(const SubmitraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Export all projects'));
    await tester.pumpAndSettle();

    expect(sharedText, isNotNull);
    expect(copiedText, sharedText);
    expect(jsonDecode(copiedText!)['projects'][0]['name'], 'Backup App');
    expect(find.text('Exported JSON copied to clipboard.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('System back from a direct import route opens Settings', (
    tester,
  ) async {
    router.go('/settings/import');
    await tester.pumpWidget(const SubmitraApp());
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Departures'), findsOneWidget);
  });

  testWidgets('Dashboard modules keep saved changes after returning', (
    tester,
  ) async {
    final repository = ProjectRepository.instance;
    await repository.importFromJson('{"name":"Dashboard App","id":"demo"}');
    await tester.pumpWidget(const SubmitraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dashboard App'));
    await tester.pumpAndSettle();

    final sdkStack = find.text('SDK stack');
    await tester.ensureVisible(sdkStack);
    await tester.tap(sdkStack);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Firebase Analytics'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PrimaryButton, 'Done · 1 selected'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard App'), findsOneWidget);

    final yourData = find.text('Your data');
    await tester.ensureVisible(yourData);
    await tester.tap(yourData);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Email Address'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PrimaryButton, 'Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PrimaryButton, 'Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PrimaryButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard App'), findsOneWidget);

    final checklist = find.text('Checklist');
    await tester.ensureVisible(checklist);
    await tester.tap(checklist);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Launch screen present'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Dashboard App'), findsOneWidget);

    final outputs = find.text('Generate store answers');
    await tester.ensureVisible(outputs);
    await tester.tap(outputs);
    await tester.pumpAndSettle();
    expect(find.text('Outputs'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    final project = repository.getById('demo')!;
    expect(project.sdkIds, {'firebase_analytics'});
    expect(project.ownData.single.dataType, 'email_address');
    expect(project.checklist, {'ios_2': true});
    expect(find.text('Dashboard App'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Create project, open dashboard, visit modules and go back safely',
    (WidgetTester tester) async {
      await tester.pumpWidget(const SubmitraApp());
      await tester.pumpAndSettle();

      // Tap New project
      await tester.tap(find.text('New project').first);
      await tester.pumpAndSettle();
      expect(find.text('New project'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'FlightCheck');
      await tester.pump();
      await tester.tap(find.text('Save project'));
      await tester.pumpAndSettle();

      // Back at Home with FlightCheck listed
      expect(find.text('Departures'), findsOneWidget);
      expect(find.text('FlightCheck'), findsOneWidget);

      // Open Dashboard
      await tester.tap(find.text('FlightCheck'));
      await tester.pumpAndSettle();
      expect(find.text('SDK stack'), findsOneWidget);

      // Open Permissions -> Add permission -> Back -> Back
      await tester.ensureVisible(find.text('Permissions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Permissions'));
      await tester.pumpAndSettle();
      expect(find.text('Permissions'), findsOneWidget);

      await tester.tap(find.text('Add permission').last);
      await tester.pumpAndSettle();
      expect(find.text('Permission editor'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Permissions'), findsOneWidget);

      await tester.tap(find.text('Add permission').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'Use the camera to scan tickets.',
      );
      final savePermission = find.widgetWithText(
        PrimaryButton,
        'Save permission',
      );
      await tester.ensureVisible(savePermission);
      await tester.pumpAndSettle();
      await tester.tap(savePermission);
      await tester.pumpAndSettle();
      expect(find.text('Permissions'), findsOneWidget);
      expect(
        ProjectRepository.instance
            .getAll()
            .single
            .permissions
            .single
            .capabilityId,
        'camera',
      );

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('FlightCheck'), findsOneWidget);

      // Back to Home
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Departures'), findsOneWidget);
    },
  );

  test('ProjectRepository exportAllJson and importFromJson round-trip and validation', () async {
    final directory = await Directory.systemTemp.createTemp('submitra_test_');
    Hive.init(directory.path);
    addTearDown(() async {
      await Hive.deleteBoxFromDisk('projects');
      await directory.delete();
    });
    await Hive.openBox('projects');
    final project = Project(
      id: 'p1',
      name: 'TestApp',
      bundleId: 'com.test.app',
      stores: {StoreTarget.appStore},
      traits: const AppTraits(
        hasAccounts: false,
        thirdPartyLogin: false,
        hasIAP: false,
        hasSubscriptions: false,
        hasAds: false,
        hasUGC: false,
        forKids: false,
        usesTracking: false,
      ),
      sdkIds: {'firebase_analytics'},
      ownData: [
        DataPractice(
          dataType: 'email_address',
          purposes: const {'app_functionality'},
          linkedToUser: true,
          usedForTracking: false,
          optional: false,
          source: 'own',
        ),
      ],
      permissions: [
        PermissionEntry(
          capabilityId: 'camera',
          featureDescription: 'Scan tickets',
          generatedText: 'Use the camera to scan tickets.',
        ),
      ],
      checklist: const {'ios_1': true},
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 2),
      colorTag: 'signal',
    );

    await ProjectRepository.instance.save(project);
    final exported = ProjectRepository.instance.exportAllJson();
    await ProjectRepository.instance.clearAll();
    expect(ProjectRepository.instance.getAll(), isEmpty);

    final importedCount = await ProjectRepository.instance.importFromJson(
      exported,
    );
    expect(importedCount, 1);
    await Hive.close();
    await Hive.openBox('projects');
    expect(ProjectRepository.instance.getAll().single.toMap(), project.toMap());

    await expectLater(
      ProjectRepository.instance.importFromJson(
        '[{"name":"Valid project"},{"name":"Broken project","sdkIds":false}]',
      ),
      throwsA(isA<FormatException>()),
    );
    expect(ProjectRepository.instance.getAll().single.id, 'p1');

    await expectLater(
      ProjectRepository.instance.importFromJson(
        '[{"name":"New project"},{"id":"p1","name":"Broken update","permissions":["camera"]}]',
      ),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('Project 2 field "permissions"'),
        ),
      ),
    );
    expect(ProjectRepository.instance.getAll().single.toMap(), project.toMap());

    await ProjectRepository.instance.importFromJson(
      '[{"id":"p2","name":"Another project"}]',
    );
    final updated = project.copyWith(name: 'Updated app');
    await ProjectRepository.instance.importFromJson(
      jsonEncode(updated.toMap()),
    );
    expect(ProjectRepository.instance.getById('p1')!.toMap(), updated.toMap());
    expect(ProjectRepository.instance.getById('p2')!.name, 'Another project');
    expect(ProjectRepository.instance.getAll(), hasLength(2));
  });
}
