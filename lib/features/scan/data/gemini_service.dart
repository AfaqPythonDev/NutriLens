import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:nutrilens/core/config/env.dart';
import 'package:nutrilens/core/errors/failures.dart';
import 'package:nutrilens/core/network/dio_client.dart';
import 'package:nutrilens/models/food_result.dart';
import 'package:nutrilens/models/nutrition.dart';

/// Gemini Vision AI Food Recognition & Nutrition Service.
class GeminiService {
  final DioClient _dioClient;
  static const double kFoodThreshold = 0.55;

  GeminiService({DioClient? dioClient}) : _dioClient = dioClient ?? DioClient();

  /// List of Gemini models to try in order of preference & compatibility
  static const List<String> _kCandidateModels = [
    'gemini-2.5-flash',
    'gemini-2.0-flash',
    'gemini-flash-latest',
  ];

  /// System prompt strictly enforcing JSON format and non-food rejection logic per Section 7.
  static const String _kPrompt = '''
You are a nutrition vision assistant. Analyze the attached image.
Return ONLY valid minified JSON, no markdown formatting or code fences, matching this schema:
{
  "is_food": boolean,
  "confidence": number,
  "food_name": string,
  "category": string,
  "serving_description": string,
  "serving_grams": number,
  "calories_kcal": number,
  "protein_g": number,
  "carbs_g": number,
  "fat_g": number,
  "notes": string
}
Rules:
- If the image is NOT food/drink (people, objects, screenshots, animals, empty plates, landscapes, tools, etc.), set is_food=false, confidence accordingly, and all numeric fields to 0.
- Never invent a food if none is present.
- Numbers must be realistic per the serving described.
''';

  /// Analyze image using Gemini Multimodal Vision REST API
  Future<FoodResult> analyzeFoodImage(File imageFile) async {
    final apiKey = await Env.getGeminiApiKey();
    if (apiKey.isEmpty) {
      throw const ServiceFailure(
        'Food recognition AI service is not configured. Please contact support.',
        code: 'MISSING_API_KEY',
      );
    }

    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);
    final mimeType = _mimeTypeForPath(imageFile.path);

    final requestBody = {
      "contents": [
        {
          "parts": [
            {"text": _kPrompt},
            {
              "inline_data": {
                "mime_type": mimeType,
                "data": base64Image
              }
            }
          ]
        }
      ],
      "generationConfig": {
        "response_mime_type": "application/json",
        "temperature": 0.2
      }
    };

    String lastError = 'Failed to communicate with Gemini AI.';

    // Try candidate models sequentially until one succeeds
    for (final model in _kCandidateModels) {
      final url =
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey';

      try {
        final response = await _dioClient.dio.post(
          url,
          data: requestBody,
          options: Options(headers: {'Content-Type': 'application/json'}),
        );

        if (response.statusCode == 200 && response.data != null) {
          final candidates = response.data['candidates'] as List?;
          if (candidates != null && candidates.isNotEmpty) {
            final parts = candidates[0]['content']['parts'] as List?;
            if (parts != null && parts.isNotEmpty) {
              final rawText = parts[0]['text'] as String? ?? '';
              return parseGeminiResponse(rawText, imagePath: imageFile.path);
            }
          }
        }
      } on DioException catch (e) {
        lastError = _extractError(e);
        // If error is about model availability, try next candidate model
        if (lastError.contains('is no longer available') ||
            lastError.contains('not found') ||
            lastError.contains('404')) {
          continue;
        }
        throw ServiceFailure(lastError, code: 'GEMINI_API_ERROR');
      } catch (e) {
        if (e is Failure) rethrow;
        lastError = e.toString();
      }
    }

    throw ServiceFailure(lastError, code: 'GEMINI_API_ERROR');
  }

  static String _mimeTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    if (lower.endsWith('.heif')) return 'image/heif';
    return 'image/jpeg';
  }

  static String _extractError(DioException e) {
    if (e.response != null && e.response?.data is Map) {
      final data = e.response!.data as Map;
      final error = data['error'];
      if (error is Map) {
        final message = error['message'];
        if (message is String && message.isNotEmpty) return message;
      }
      return e.message ?? 'Bad response from Gemini API.';
    }
    return e.message ?? 'Unexpected network error occurred.';
  }

  /// Clean & parse minified JSON response from Gemini
  FoodResult parseGeminiResponse(String rawText, {String? imagePath}) {
    try {
      // Clean JSON fences if present
      String cleanText = rawText.trim();
      if (cleanText.startsWith('```json')) {
        cleanText = cleanText.substring(7);
      }
      if (cleanText.startsWith('```')) {
        cleanText = cleanText.substring(3);
      }
      if (cleanText.endsWith('```')) {
        cleanText = cleanText.substring(0, cleanText.length - 3);
      }
      cleanText = cleanText.trim();

      final Map<String, dynamic> json = jsonDecode(cleanText);

      final bool isFood = json['is_food'] as bool? ?? false;
      final double confidence = (json['confidence'] as num?)?.toDouble() ?? 0.0;

      // Rejection logic per spec Section 7
      if (!isFood || confidence < kFoodThreshold) {
        return FoodResult.rejected(
          reason: isFood
              ? "We couldn't confidently identify a specific food item."
              : "This photo doesn't appear to contain edible food or drink.",
          imagePath: imagePath,
        );
      }

      final String foodName = json['food_name'] as String? ?? 'Identified Meal';
      final String category = json['category'] as String? ?? 'Mixed Dish';
      final String servingDesc = json['serving_description'] as String? ?? '1 portion (~100g)';
      final double servingGrams = (json['serving_grams'] as num?)?.toDouble() ?? 100.0;
      final double calories = (json['calories_kcal'] as num?)?.toDouble() ?? 0.0;
      final double protein = (json['protein_g'] as num?)?.toDouble() ?? 0.0;
      final double carbs = (json['carbs_g'] as num?)?.toDouble() ?? 0.0;
      final double fat = (json['fat_g'] as num?)?.toDouble() ?? 0.0;
      final String notes = json['notes'] as String? ?? '';

      return FoodResult(
        id: 'gemini_${DateTime.now().millisecondsSinceEpoch}',
        name: foodName,
        category: category,
        confidence: confidence,
        isFood: true,
        servingDescription: servingDesc,
        nutrition: Nutrition(
          calories: calories,
          protein: protein,
          carbs: carbs,
          fat: fat,
          servingGrams: servingGrams > 0 ? servingGrams : 100.0,
        ),
        source: FoodSource.gemini,
        imagePath: imagePath,
        notes: notes,
      );
    } catch (e) {
      return FoodResult.rejected(
        reason: 'Failed to process food recognition response.',
        imagePath: imagePath,
      );
    }
  }
}
