import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:store_readiness_kit/app.dart';

void main() {
  testWidgets('SubmitraApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SubmitraApp());

    // Verify app structure exists
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
