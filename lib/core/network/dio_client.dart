import 'package:dio/dio.dart';
import '../errors/failures.dart';

/// Central Dio HTTP client for external API requests (Open Food Facts, USDA, Gemini).
class DioClient {
  late final Dio _dio;

  DioClient({Dio? dio}) {
    _dio = dio ??
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 60),
            sendTimeout: const Duration(seconds: 60),
            headers: {
              'User-Agent': 'NutriLens/1.0 (contact@nutrilens.app)',
              'Accept': 'application/json',
            },
          ),
        );

    _dio.interceptors.add(
      LogInterceptor(
        request: false,
        requestHeader: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      ),
    );
  }

  Dio get dio => _dio;

  /// Helper to convert DioException into typed Failure models.
  Failure handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure('Connection timed out. Please try again.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 429) {
          return const ApiRateLimitFailure();
        }
        return ServiceFailure(
          'Server returned error code $statusCode',
          code: 'HTTP_$statusCode',
        );
      default:
        return ServiceFailure(error.message ?? 'Unexpected network error occurred.');
    }
  }
}
