/// Environment variable configuration for NutriLens.
/// Reads --dart-define parameters injected at build time (e.g., via Codemagic CI/CD).
class Env {
  Env._();

  /// Gemini Multimodal Vision API Key
  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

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
