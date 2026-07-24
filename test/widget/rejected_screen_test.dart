import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrilens/features/scan/presentation/rejected_screen.dart';

void main() {
  testWidgets('RejectedScreen displays friendly failure message and retake action buttons',
      (WidgetTester tester) async {
    const testReason = "This photo doesn't look like food. Point the camera at a meal or drink.";

    await tester.pumpWidget(
      const MaterialApp(
        home: RejectedScreen(reason: testReason),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("That Doesn't Look Like Food"), findsOneWidget);
    expect(find.text(testReason), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Search Manually'), findsOneWidget);
  });
}
