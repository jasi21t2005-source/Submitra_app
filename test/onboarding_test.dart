import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:store_readiness_kit/app.dart';
import 'package:store_readiness_kit/core/router.dart';
import 'package:store_readiness_kit/core/strings.dart';
import 'package:store_readiness_kit/core/theme/submitra_theme.dart';

void main() {
  setUp(() {
    router.go('/');
  });

  testWidgets('Onboarding navigates through all 3 pages and opens HomeScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SubmitraApp());
    await tester.pumpAndSettle();

    // Page 1
    expect(find.text(onboardingPage1Headline), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Page 2
    expect(find.text(onboardingPage2Headline), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Page 3
    expect(find.text(onboardingPage3Headline), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Arrived at HomeScreen
    expect(find.text('Departures'), findsOneWidget);
  });

  testWidgets('Onboarding Skip button opens HomeScreen immediately', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SubmitraApp());
    await tester.pumpAndSettle();

    expect(find.text(onboardingPage1Headline), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Departures'), findsOneWidget);
  });

  test('SubmitraColors light and dark palettes are fully opaque', () {
    for (final palette in [SubmitraColors.light(), SubmitraColors.dark()]) {
      final colors = <Color>[
        palette.ink,
        palette.surface,
        palette.surfaceRaised,
        palette.hairline,
        palette.paper,
        palette.paperInk,
        palette.paperMuted,
        palette.textPrimary,
        palette.textSecondary,
        palette.textTertiary,
        palette.signal,
        palette.onSignal,
        palette.cleared,
        palette.hold,
        palette.rejected,
        palette.info,
      ];
      for (final c in colors) {
        expect(c.a, 1.0, reason: 'Expected opaque color for $c');
      }
    }
  });
}
