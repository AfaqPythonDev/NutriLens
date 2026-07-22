/// Utility class for fitness & nutrition math:
/// Mifflin-St Jeor BMR, TDEE calculation, and daily calorie/macro targets.
class NutritionCalculator {
  NutritionCalculator._();

  /// Calculate Basal Metabolic Rate (BMR) via Mifflin-St Jeor equation.
  static double calculateBmr({
    required String gender,
    required double weightKg,
    required double heightCm,
    required int age,
  }) {
    final base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    if (gender.toLowerCase() == 'female' || gender.toLowerCase() == 'woman') {
      return base - 161;
    } else {
      return base + 5;
    }
  }

  /// Calculate Total Daily Energy Expenditure (TDEE).
  static double calculateTdee({
    required double bmr,
    required String activityLevel,
  }) {
    final factor = getActivityMultiplier(activityLevel);
    return bmr * factor;
  }

  /// Activity multipliers
  static double getActivityMultiplier(String activityLevel) {
    switch (activityLevel.toLowerCase()) {
      case 'sedentary':
        return 1.2;
      case 'light':
      case 'lightly active':
        return 1.375;
      case 'moderate':
      case 'moderately active':
        return 1.55;
      case 'active':
      case 'very active':
        return 1.725;
      case 'extra active':
      case 'athlete':
        return 1.9;
      default:
        return 1.55;
    }
  }

  /// Calculate daily target calories based on user goal.
  static int calculateCalorieTarget({
    required double tdee,
    required String goal,
  }) {
    switch (goal.toLowerCase()) {
      case 'lose':
      case 'fat_loss':
      case 'weight_loss':
        return (tdee - 400).round();
      case 'gain':
      case 'muscle_gain':
      case 'hypertrophy':
        return (tdee + 350).round();
      case 'maintain':
      case 'recomp':
      default:
        return tdee.round();
    }
  }

  /// Calculate daily protein target in grams (default 1.8 g/kg for gym users).
  static double calculateProteinTarget({
    required double weightKg,
    double multiplierGramsPerKg = 1.8,
  }) {
    return (weightKg * multiplierGramsPerKg);
  }

  /// Calculate daily carbohydrate target in grams based on remaining calories.
  static double calculateCarbTarget({
    required int totalCalories,
    required double proteinGrams,
    double carbRatioOfRemaining = 0.55,
  }) {
    final proteinCalories = proteinGrams * 4;
    final remainingCalories = (totalCalories - proteinCalories).clamp(0.0, double.infinity);
    final carbCalories = remainingCalories * carbRatioOfRemaining;
    return carbCalories / 4;
  }

  /// Calculate daily fat target in grams based on remaining calories.
  static double calculateFatTarget({
    required int totalCalories,
    required double proteinGrams,
    double fatRatioOfRemaining = 0.45,
  }) {
    final proteinCalories = proteinGrams * 4;
    final remainingCalories = (totalCalories - proteinCalories).clamp(0.0, double.infinity);
    final fatCalories = remainingCalories * fatRatioOfRemaining;
    return fatCalories / 9;
  }
}
