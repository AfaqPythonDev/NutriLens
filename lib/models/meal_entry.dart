import 'package:flutter/foundation.dart';
import 'food_result.dart';
import 'nutrition.dart';

enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeX on MealType {
  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }
}

@immutable
class MealEntry {
  final String id;
  final String userId;
  final DateTime timestamp;
  final MealType type;
  final FoodResult food;
  final double portionMultiplier;
  final Nutrition computed;

  const MealEntry({
    required this.id,
    required this.userId,
    required this.timestamp,
    required this.type,
    required this.food,
    required this.portionMultiplier,
    required this.computed,
  });

  factory MealEntry.create({
    required String userId,
    required MealType type,
    required FoodResult food,
    required double portionMultiplier,
    DateTime? timestamp,
  }) {
    final now = timestamp ?? DateTime.now();
    final computedNutrition = food.nutrition.scaleByMultiplier(portionMultiplier);
    return MealEntry(
      id: '${now.millisecondsSinceEpoch}_${food.id}',
      userId: userId,
      timestamp: now,
      type: type,
      food: food,
      portionMultiplier: portionMultiplier,
      computed: computedNutrition,
    );
  }

  factory MealEntry.fromJson(Map<String, dynamic> json) {
    return MealEntry(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? 'guest',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      type: MealType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => MealType.snack,
      ),
      food: FoodResult.fromJson(json['food'] as Map<String, dynamic>),
      portionMultiplier: (json['portionMultiplier'] as num?)?.toDouble() ?? 1.0,
      computed: Nutrition.fromJson(json['computed'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'timestamp': timestamp.toIso8601String(),
        'type': type.name,
        'food': food.toJson(),
        'portionMultiplier': portionMultiplier,
        'computed': computed.toJson(),
      };

  MealEntry copyWith({
    String? id,
    String? userId,
    DateTime? timestamp,
    MealType? type,
    FoodResult? food,
    double? portionMultiplier,
    Nutrition? computed,
  }) {
    return MealEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      food: food ?? this.food,
      portionMultiplier: portionMultiplier ?? this.portionMultiplier,
      computed: computed ?? this.computed,
    );
  }
}
