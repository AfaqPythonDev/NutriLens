import 'package:flutter/foundation.dart';

@immutable
class Nutrition {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double servingGrams;

  const Nutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.servingGrams,
  });

  factory Nutrition.zero() => const Nutrition(
        calories: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
        servingGrams: 0,
      );

  Nutrition scaleByMultiplier(double multiplier) {
    return Nutrition(
      calories: (calories * multiplier).roundToDouble(),
      protein: double.parse((protein * multiplier).toStringAsFixed(1)),
      carbs: double.parse((carbs * multiplier).toStringAsFixed(1)),
      fat: double.parse((fat * multiplier).toStringAsFixed(1)),
      servingGrams: (servingGrams * multiplier).roundToDouble(),
    );
  }

  Nutrition scaleToGrams(double targetGrams) {
    if (servingGrams <= 0) return this;
    final multiplier = targetGrams / servingGrams;
    return scaleByMultiplier(multiplier);
  }

  factory Nutrition.fromJson(Map<String, dynamic> json) {
    return Nutrition(
      calories: (json['calories'] as num?)?.toDouble() ?? 
                (json['calories_kcal'] as num?)?.toDouble() ?? 0.0,
      protein: (json['protein'] as num?)?.toDouble() ?? 
               (json['protein_g'] as num?)?.toDouble() ?? 0.0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 
             (json['carbs_g'] as num?)?.toDouble() ?? 0.0,
      fat: (json['fat'] as num?)?.toDouble() ?? 
           (json['fat_g'] as num?)?.toDouble() ?? 0.0,
      servingGrams: (json['servingGrams'] as num?)?.toDouble() ?? 
                    (json['serving_grams'] as num?)?.toDouble() ?? 100.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'servingGrams': servingGrams,
      };

  Nutrition copyWith({
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? servingGrams,
  }) {
    return Nutrition(
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      servingGrams: servingGrams ?? this.servingGrams,
    );
  }
}
