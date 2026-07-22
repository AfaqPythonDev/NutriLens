import 'package:flutter_test/flutter_test.dart';
import 'package:nutrilens/models/nutrition.dart';

void main() {
  group('Portion Math Scaling Tests', () {
    const baseNutrition = Nutrition(
      calories: 200,
      protein: 20,
      carbs: 10,
      fat: 5,
      servingGrams: 100,
    );

    test('Scaling by 1.5x multiplier accurately scales all macros', () {
      final scaled = baseNutrition.scaleByMultiplier(1.5);

      expect(scaled.calories, equals(300.0));
      expect(scaled.protein, equals(30.0));
      expect(scaled.carbs, equals(15.0));
      expect(scaled.fat, equals(7.5));
      expect(scaled.servingGrams, equals(150.0));
    });

    test('Scaling to target 250g calculates correct linear multiplier', () {
      final scaled = baseNutrition.scaleToGrams(250);

      expect(scaled.calories, equals(500.0));
      expect(scaled.protein, equals(50.0));
      expect(scaled.carbs, equals(25.0));
      expect(scaled.fat, equals(12.5));
    });
  });
}
