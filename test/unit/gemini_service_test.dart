import 'package:flutter_test/flutter_test.dart';
import 'package:nutrilens/features/scan/data/gemini_service.dart';

void main() {
  group('GeminiService JSON Parsing & Rejection Tests', () {
    final geminiService = GeminiService();

    test('Valid food response creates populated FoodResult', () {
      const sampleJsonResponse = '''
      ```json
      {
        "is_food": true,
        "confidence": 0.92,
        "food_name": "Grilled Chicken Breast with Rice",
        "category": "High Protein",
        "serving_description": "1 plate (~350g)",
        "serving_grams": 350,
        "calories_kcal": 480,
        "protein_g": 42.5,
        "carbs_g": 48.0,
        "fat_g": 9.2,
        "notes": "Lean high protein gym meal."
      }
      ```
      ''';

      final result = geminiService.parseGeminiResponse(sampleJsonResponse);

      expect(result.isFood, isTrue);
      expect(result.confidence, equals(0.92));
      expect(result.name, equals('Grilled Chicken Breast with Rice'));
      expect(result.nutrition.calories, equals(480.0));
      expect(result.nutrition.protein, equals(42.5));
    });

    test('Non-food response triggers rejection logic', () {
      const nonFoodJsonResponse = '''
      {
        "is_food": false,
        "confidence": 0.98,
        "food_name": "",
        "category": "",
        "serving_description": "",
        "serving_grams": 0,
        "calories_kcal": 0,
        "protein_g": 0,
        "carbs_g": 0,
        "fat_g": 0,
        "notes": "Image contains a computer keyboard."
      }
      ''';

      final result = geminiService.parseGeminiResponse(nonFoodJsonResponse);

      expect(result.isFood, isFalse);
      expect(result.nutrition.calories, equals(0.0));
    });
  });
}
