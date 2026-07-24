import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrilens/core/widgets/macro_ring.dart';

void main() {
  testWidgets('MacroRingDashboard displays correct calorie numbers and progress labels',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MacroRingDashboard(
            consumedCalories: 1500,
            targetCalories: 2200,
            consumedProtein: 120,
            targetProtein: 160,
            consumedCarbs: 150,
            targetCarbs: 220,
            consumedFat: 45,
            targetFat: 65,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1500 / 2200 kcal'), findsOneWidget);
    expect(find.text('700'), findsOneWidget);
    expect(find.text('kcal left'), findsOneWidget);
    expect(find.text('Protein'), findsOneWidget);
    expect(find.text('Carbs'), findsOneWidget);
    expect(find.text('Fat'), findsOneWidget);
  });
}
