import 'package:dio/dio.dart';
import '../../core/errors/failures.dart';
import '../../core/network/dio_client.dart';
import '../../models/food_result.dart';
import '../../models/nutrition.dart';

/// Service to query product nutrition via Open Food Facts barcode API.
class OpenFoodFactsService {
  final DioClient _dioClient;

  OpenFoodFactsService({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient();

  /// Query Open Food Facts product by EAN/UPC barcode
  Future<FoodResult> getProductByBarcode(String barcode) async {
    final cleanBarcode = barcode.trim();
    final url = 'https://world.openfoodfacts.org/api/v2/product/$cleanBarcode.json';

    try {
      final response = await _dioClient.dio.get(url);
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final status = data['status'];

        if (status == 1 && data.containsKey('product')) {
          final product = data['product'] as Map<String, dynamic>;
          final productName = product['product_name'] as String? ??
                              product['product_name_en'] as String? ??
                              'Packaged Food ($cleanBarcode)';
          final category = (product['categories_tags'] as List?)?.isNotEmpty == true
              ? (product['categories_tags'] as List).first.toString().replaceAll('en:', '')
              : 'Packaged Food';

          final nutriments = product['nutriments'] as Map<String, dynamic>? ?? {};

          // Extract per 100g values
          final calories = (nutriments['energy-kcal_100g'] as num?)?.toDouble() ??
              (nutriments['energy-kcal'] as num?)?.toDouble() ?? 0.0;
          final protein = (nutriments['proteins_100g'] as num?)?.toDouble() ??
              (nutriments['proteins'] as num?)?.toDouble() ?? 0.0;
          final carbs = (nutriments['carbohydrates_100g'] as num?)?.toDouble() ??
              (nutriments['carbohydrates'] as num?)?.toDouble() ?? 0.0;
          final fat = (nutriments['fat_100g'] as num?)?.toDouble() ??
              (nutriments['fat'] as num?)?.toDouble() ?? 0.0;

          final servingSizeStr = product['serving_size'] as String? ?? '100g serving';

          return FoodResult(
            id: 'off_$cleanBarcode',
            name: productName,
            category: category,
            confidence: 1.0, // High confidence for verified barcodes
            isFood: true,
            servingDescription: servingSizeStr,
            nutrition: Nutrition(
              calories: calories,
              protein: protein,
              carbs: carbs,
              fat: fat,
              servingGrams: 100.0,
            ),
            source: FoodSource.openFoodFacts,
            barcode: cleanBarcode,
            imagePath: product['image_front_small_url'] as String?,
            notes: 'Verified from Open Food Facts database.',
          );
        }
      }

      throw ServiceFailure('Product not found in Open Food Facts database for barcode: $cleanBarcode');
    } on DioException catch (e) {
      throw _dioClient.handleDioError(e);
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServiceFailure('Failed to lookup barcode: ${e.toString()}');
    }
  }
}
