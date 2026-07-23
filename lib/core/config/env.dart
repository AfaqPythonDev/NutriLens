import 'package:shared_preferences/shared_preferences.dart';

/// Environment variable configuration for NutriLens.
/// Reads --dart-define parameters injected at build time or custom keys saved in SharedPreferences.
class Env {
  Env._();

  static const String _kGeminiApiKeyStorageKey = 'nutrilens_custom_gemini_api_key';

  /// Build-time Gemini Multimodal Vision API Key
  static const String _buildTimeGeminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static String _runtimeGeminiApiKey = '';

  /// Retrieve active Gemini API Key (build-time key first, then custom stored key)
  static Future<String> getGeminiApiKey() async {
    if (_buildTimeGeminiApiKey.isNotEmpty) {
      return _buildTimeGeminiApiKey;
    }
    if (_runtimeGeminiApiKey.isNotEmpty) {
      return _runtimeGeminiApiKey;
    }
    final prefs = await SharedPreferences.getInstance();
    _runtimeGeminiApiKey = prefs.getString(_kGeminiApiKeyStorageKey) ?? '';
    return _runtimeGeminiApiKey;
  }

  /// Save custom Gemini API key to local storage
  static Future<void> setGeminiApiKey(String key) async {
    _runtimeGeminiApiKey = key.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kGeminiApiKeyStorageKey, _runtimeGeminiApiKey);
  }

  /// Synchronous fallback getter
  static String get geminiApiKey {
    if (_buildTimeGeminiApiKey.isNotEmpty) return _buildTimeGeminiApiKey;
    return _runtimeGeminiApiKey;
  }

  /// Check if Gemini API key is configured
  static Future<bool> hasGeminiApiKey() async {
    final key = await getGeminiApiKey();
    return key.isNotEmpty;
  }

  /// USDA FoodData Central API Key
  static const String usdaApiKey = String.fromEnvironment(
    'USDA_API_KEY',
    defaultValue: 'DEMO_KEY',
  );

  /// Enable on-device TFLite food filter (Phase 2 feature flag)
  static const bool enableOnDeviceTflite = bool.fromEnvironment(
    'ENABLE_TFLITE',
    defaultValue: false,
  );
}
