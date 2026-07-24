import 'package:flutter/foundation.dart';

@immutable
class FoodDbItem {
  final String id;
  final String name;
  final String brand;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double servingSize;
  final String servingUnit;
  final String barcode;
  final bool isVerified;
  final DateTime updatedAt;

  const FoodDbItem({
    required this.id,
    required this.name,
    this.brand = '',
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.servingSize = 100.0,
    this.servingUnit = 'g',
    this.barcode = '',
    this.isVerified = true,
    required this.updatedAt,
  });

  factory FoodDbItem.fromJson(Map<String, dynamic> json) {
    return FoodDbItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0.0,
      servingSize: (json['servingSize'] as num?)?.toDouble() ?? 100.0,
      servingUnit: json['servingUnit'] as String? ?? 'g',
      barcode: json['barcode'] as String? ?? '',
      isVerified: json['isVerified'] as bool? ?? true,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'servingSize': servingSize,
        'servingUnit': servingUnit,
        'barcode': barcode,
        'isVerified': isVerified,
        'updatedAt': updatedAt.toIso8601String(),
      };

  FoodDbItem copyWith({
    String? id,
    String? name,
    String? brand,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? servingSize,
    String? servingUnit,
    String? barcode,
    bool? isVerified,
    DateTime? updatedAt,
  }) {
    return FoodDbItem(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      servingSize: servingSize ?? this.servingSize,
      servingUnit: servingUnit ?? this.servingUnit,
      barcode: barcode ?? this.barcode,
      isVerified: isVerified ?? this.isVerified,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
