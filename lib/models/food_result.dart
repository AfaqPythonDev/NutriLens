import 'package:flutter/foundation.dart';
import 'nutrition.dart';

enum FoodSource { gemini, openFoodFacts, usda, manual }

@immutable
class FoodResult {
  final String id;
  final String name;
  final String category;
  final double confidence;
  final bool isFood;
  final String servingDescription;
  final Nutrition nutrition;
  final FoodSource source;
  final String? imagePath;
  final String? barcode;
  final String? notes;

  const FoodResult({
    required this.id,
    required this.name,
    required this.category,
    required this.confidence,
    required this.isFood,
    required this.servingDescription,
    required this.nutrition,
    required this.source,
    this.imagePath,
    this.barcode,
    this.notes,
  });

  factory FoodResult.rejected({
    required String reason,
    String? imagePath,
  }) {
    return FoodResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Unrecognized Item',
      category: 'Not Food',
      confidence: 0.0,
      isFood: false,
      servingDescription: '',
      nutrition: Nutrition.zero(),
      source: FoodSource.gemini,
      imagePath: imagePath,
      notes: reason,
    );
  }

  factory FoodResult.fromJson(Map<String, dynamic> json) {
    return FoodResult(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: json['food_name'] as String? ?? json['name'] as String? ?? 'Unknown Food',
      category: json['category'] as String? ?? 'General',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      isFood: json['is_food'] as bool? ?? json['isFood'] as bool? ?? true,
      servingDescription: json['serving_description'] as String? ?? 
                          json['servingDescription'] as String? ?? '1 serving',
      nutrition: json['nutrition'] != null
          ? Nutrition.fromJson(json['nutrition'] as Map<String, dynamic>)
          : Nutrition.fromJson(json),
      source: FoodSource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => FoodSource.gemini,
      ),
      imagePath: json['imagePath'] as String?,
      barcode: json['barcode'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'confidence': confidence,
        'isFood': isFood,
        'servingDescription': servingDescription,
        'nutrition': nutrition.toJson(),
        'source': source.name,
        'imagePath': imagePath,
        'barcode': barcode,
        'notes': notes,
      };

  FoodResult copyWith({
    String? id,
    String? name,
    String? category,
    double? confidence,
    bool? isFood,
    String? servingDescription,
    Nutrition? nutrition,
    FoodSource? source,
    String? imagePath,
    String? barcode,
    String? notes,
  }) {
    return FoodResult(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      confidence: confidence ?? this.confidence,
      isFood: isFood ?? this.isFood,
      servingDescription: servingDescription ?? this.servingDescription,
      nutrition: nutrition ?? this.nutrition,
      source: source ?? this.source,
      imagePath: imagePath ?? this.imagePath,
      barcode: barcode ?? this.barcode,
      notes: notes ?? this.notes,
    );
  }
}
