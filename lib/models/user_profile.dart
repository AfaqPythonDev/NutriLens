import 'package:flutter/foundation.dart';
import '../core/utils/nutrition_calculator.dart';

@immutable
class UserProfile {
  final String uid;
  final String name;
  final String gender; // male | female
  final int age;
  final double heightCm;
  final double weightKg;
  final String activityLevel; // sedentary | light | moderate | active | extra
  final String goal; // lose | maintain | gain
  final int calorieTarget;
  final double proteinTarget;
  final double carbTarget;
  final double fatTarget;
  final String units; // metric | imperial
  final String theme; // dark | light

  const UserProfile({
    required this.uid,
    this.name = 'Gym Member',
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.goal,
    required this.calorieTarget,
    required this.proteinTarget,
    required this.carbTarget,
    required this.fatTarget,
    required this.units,
    required this.theme,
  });

  /// Factory to construct default initial profile or calculate targets from metrics.
  factory UserProfile.create({
    required String uid,
    String name = 'Gym Member',
    required String gender,
    required int age,
    required double heightCm,
    required double weightKg,
    required String activityLevel,
    required String goal,
    String units = 'metric',
    String theme = 'dark',
  }) {
    final bmr = NutritionCalculator.calculateBmr(
      gender: gender,
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
    );
    final tdee = NutritionCalculator.calculateTdee(bmr: bmr, activityLevel: activityLevel);
    final calories = NutritionCalculator.calculateCalorieTarget(tdee: tdee, goal: goal);
    final protein = NutritionCalculator.calculateProteinTarget(weightKg: weightKg);
    final carbs = NutritionCalculator.calculateCarbTarget(totalCalories: calories, proteinGrams: protein);
    final fat = NutritionCalculator.calculateFatTarget(totalCalories: calories, proteinGrams: protein);

    return UserProfile(
      uid: uid,
      name: name,
      gender: gender,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
      activityLevel: activityLevel,
      goal: goal,
      calorieTarget: calories,
      proteinTarget: double.parse(protein.toStringAsFixed(1)),
      carbTarget: double.parse(carbs.toStringAsFixed(1)),
      fatTarget: double.parse(fat.toStringAsFixed(1)),
      units: units,
      theme: theme,
    );
  }

  factory UserProfile.defaultGuest() => UserProfile.create(
        uid: 'guest',
        name: 'Guest Gym Member',
        gender: 'male',
        age: 25,
        heightCm: 175.0,
        weightKg: 75.0,
        activityLevel: 'moderate',
        goal: 'maintain',
      );

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String? ?? 'guest',
      name: json['name'] as String? ?? 'Gym Member',
      gender: json['gender'] as String? ?? 'male',
      age: json['age'] as int? ?? 25,
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 175.0,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 75.0,
      activityLevel: json['activityLevel'] as String? ?? 'moderate',
      goal: json['goal'] as String? ?? 'maintain',
      calorieTarget: json['calorieTarget'] as int? ?? 2200,
      proteinTarget: (json['proteinTarget'] as num?)?.toDouble() ?? 135.0,
      carbTarget: (json['carbTarget'] as num?)?.toDouble() ?? 250.0,
      fatTarget: (json['fatTarget'] as num?)?.toDouble() ?? 70.0,
      units: json['units'] as String? ?? 'metric',
      theme: json['theme'] as String? ?? 'dark',
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'name': name,
        'gender': gender,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'activityLevel': activityLevel,
        'goal': goal,
        'calorieTarget': calorieTarget,
        'proteinTarget': proteinTarget,
        'carbTarget': carbTarget,
        'fatTarget': fatTarget,
        'units': units,
        'theme': theme,
      };

  UserProfile copyWith({
    String? uid,
    String? name,
    String? gender,
    int? age,
    double? heightCm,
    double? weightKg,
    String? activityLevel,
    String? goal,
    int? calorieTarget,
    double? proteinTarget,
    double? carbTarget,
    double? fatTarget,
    String? units,
    String? theme,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      goal: goal ?? this.goal,
      calorieTarget: calorieTarget ?? this.calorieTarget,
      proteinTarget: proteinTarget ?? this.proteinTarget,
      carbTarget: carbTarget ?? this.carbTarget,
      fatTarget: fatTarget ?? this.fatTarget,
      units: units ?? this.units,
      theme: theme ?? this.theme,
    );
  }
}
