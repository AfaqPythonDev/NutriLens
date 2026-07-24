import 'package:dio/dio.dart';
import '../../core/config/env.dart';
import '../../core/errors/failures.dart';
import '../../core/network/dio_client.dart';
import '../../models/food_result.dart';
import '../../models/nutrition.dart';

/// Service to query USDA FoodData Central manual search API.
class UsdaService {
  final DioClient _dioClient;

  UsdaService({DioClient? dioClient}) : _dioClient = dioClient ?? DioClient();

  /// Search food database by text query
  Future<List<FoodResult>> searchFood(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    const apiKey = Env.usdaApiKey;
    const url = 'https://api.nal.usda.gov/fdc/v1/foods/search';

    try {
      final response = await _dioClient.dio.get(
        url,
        queryParameters: {
          'query': cleanQuery,
          'pageSize': 15,
          'api_key': apiKey,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final foods = response.data['foods'] as List? ?? [];
        return foods.map((foodJson) => _mapUsdaJsonToFoodResult(foodJson)).toList();
      }

      return [];
    } on DioException catch (e) {
      throw _dioClient.handleDioError(e);
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServiceFailure('USDA Food Search failed: ${e.toString()}');
    }
  }

  FoodResult _mapUsdaJsonToFoodResult(Map<String, dynamic> json) {
    final fdcId = json['fdcId'].toString();
    final description = json['description'] as String? ?? 'Generic Food Item';
    final brandOwner = json['brandOwner'] as String? ?? json['dataType'] as String? ?? 'USDA Generic';

    double calories = 0.0;
    double protein = 0.0;
    double carbs = 0.0;
    double fat = 0.0;

    final nutrients = json['foodNutrients'] as List? ?? [];
    for (final item in nutrients) {
      final name = (item['nutrientName'] as String? ?? '').toLowerCase();
      final value = (item['value'] as num?)?.toDouble() ?? 0.0;

      if (name.contains('energy') || name.contains('kcal')) {
        calories = value;
      } else if (name.contains('protein')) {
        protein = value;
      } else if (name.contains('carbohydrate')) {
        carbs = value;
      } else if (name.contains('total lipid') || name.contains('fat')) {
        fat = value;
      }
    }

    return FoodResult(
      id: 'usda_$fdcId',
      name: description,
      category: brandOwner,
      confidence: 1.0,
      isFood: true,
      servingDescription: '100g standard serving',
      nutrition: Nutrition(
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        servingGrams: 100.0,
      ),
      source: FoodSource.usda,
      notes: 'Source: USDA FoodData Central DB (FDC ID: $fdcId)',
    );
  }
}
