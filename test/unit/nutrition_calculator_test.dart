import 'package:flutter_test/flutter_test.dart';
import 'package:nutrilens/core/utils/nutrition_calculator.dart';

void main() {
  group('NutritionCalculator Math Tests', () {
    test('Mifflin-St Jeor BMR calculation for Male', () {
      final bmr = NutritionCalculator.calculateBmr(
        gender: 'male',
        weightKg: 75.0,
        heightCm: 175.0,
        age: 25,
      );

      // Formula: (10 * 75) + (6.25 * 175) - (5 * 25) + 5
      // = 750 + 1093.75 - 125 + 5 = 1723.75
      expect(bmr, equals(1723.75));
    });

    test('Mifflin-St Jeor BMR calculation for Female', () {
      final bmr = NutritionCalculator.calculateBmr(
        gender: 'female',
        weightKg: 60.0,
        heightCm: 165.0,
        age: 30,
      );

      // Formula: (10 * 60) + (6.25 * 165) - (5 * 30) - 161
      // = 600 + 1031.25 - 150 - 161 = 1320.25
      expect(bmr, equals(1320.25));
    });

    test('TDEE Calculation with activity multipliers', () {
      const bmr = 1700.0;
      final tdeeModerate = NutritionCalculator.calculateTdee(bmr: bmr, activityLevel: 'moderate');
      expect(tdeeModerate, equals(1700.0 * 1.55));
    });

    test('Calorie Target based on fitness goals', () {
      const tdee = 2200.0;
      final fatLossTarget = NutritionCalculator.calculateCalorieTarget(tdee: tdee, goal: 'lose');
      final maintainTarget = NutritionCalculator.calculateCalorieTarget(tdee: tdee, goal: 'maintain');
      final gainTarget = NutritionCalculator.calculateCalorieTarget(tdee: tdee, goal: 'gain');

      expect(fatLossTarget, equals(1800));
      expect(maintainTarget, equals(2200));
      expect(gainTarget, equals(2550));
    });

    test('Protein Target calculation (1.8 g/kg default)', () {
      final protein = NutritionCalculator.calculateProteinTarget(weightKg: 80.0);
      expect(protein, equals(144.0));
    });
  });
}
