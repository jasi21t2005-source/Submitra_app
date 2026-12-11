import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:store_readiness_kit/app.dart';
import 'package:store_readiness_kit/core/router.dart';
import 'package:store_readiness_kit/core/widgets/primary_button.dart';

void main() {
  setUp(() {
    router.go('/home');
  });

  Future<void> openDecoder(WidgetTester tester) async {
    await tester.pumpWidget(const SubmitraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.document_scanner_rounded));
    await tester.pumpAndSettle();
  }

  Future<void> decode(WidgetTester tester, String message) async {
    await tester.enterText(find.byType(TextField), message);
    await tester.pump();
    final button = find.widgetWithText(PrimaryButton, 'Decode');
    await tester.ensureVisible(button);
    expect(tester.widget<PrimaryButton>(button).enabled, isTrue);
    await tester.runAsync(() async {
      await tester.tap(button);
      await rootBundle.loadString('assets/catalog/guidelines.json');
    });
    await tester.pumpAndSettle();
  }

  testWidgets('Privacy and screenshot messages show different guidance', (
    tester,
  ) async {
    await openDecoder(tester);

    await decode(tester, '''
Guideline 5.1.1 - Data Collection and Storage

The camera permission message does not clearly explain why the app needs camera access. Please update the message to describe how the camera is used and provide a specific example.
''');
    expect(find.text('5.1.1'), findsOneWidget);
    expect(find.text('Data Collection and Storage'), findsOneWidget);
    expect(find.textContaining('specific purpose'), findsOneWidget);
    expect(find.text('2.3.3'), findsNothing);

    await decode(tester, '''
Guideline 2.3.3 - Accurate Metadata

The App Store screenshots show only the launch screen. Please upload screenshots that show the app in use and highlight its main features.
''');
    expect(find.text('2.3.3'), findsOneWidget);
    expect(find.text('App Store Screenshots'), findsOneWidget);
    expect(find.textContaining('Capture the app in use'), findsOneWidget);
    expect(find.text('5.1.1'), findsNothing);
    expect(find.text('Data Collection and Storage'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(find.text('2.3.3'), findsNothing);
    expect(
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).enabled,
      isFalse,
    );
  });

  testWidgets('Shows each code once and keeps parent and unlisted codes', (
    tester,
  ) async {
    await openDecoder(tester);
    await decode(
      tester,
      'Guideline 5.1.1 (V), guideline 2.3.3, guideline 9.9.9, '
      'and guideline 2.3.3 again. Tested on iOS 2.1.',
    );

    expect(find.text('5.1.1(v)'), findsOneWidget);
    expect(find.text('Related guidance for 5.1.1'), findsOneWidget);
    expect(find.text('2.3.3'), findsOneWidget);
    expect(find.text('9.9.9'), findsOneWidget);
    expect(find.text('Guideline details unavailable'), findsOneWidget);
    expect(find.text('2.1'), findsNothing);
    expect(
      tester.getTopLeft(find.text('5.1.1(v)')).dy,
      lessThan(tester.getTopLeft(find.text('2.3.3')).dy),
    );
  });

  testWidgets('Distinguishes keyword suggestions from no matching result', (
    tester,
  ) async {
    await openDecoder(tester);
    await decode(tester, 'The screenshots only show the launch screen.');
    expect(find.text('2.3.3'), findsOneWidget);
    expect(find.text('Possible match by keywords'), findsOneWidget);
    expect(find.text('Reply template'), findsNothing);

    await decode(tester, 'Tested version 2.3.3 on iOS 5.1.1. Thank you.');
    expect(
      find.text('No guideline number or matching topic found.'),
      findsOneWidget,
    );
    expect(find.text('2.3.3'), findsNothing);
    expect(find.text('5.1.1'), findsNothing);
  });
}
