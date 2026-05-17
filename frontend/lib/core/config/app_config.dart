import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application configuration. Reads values in this order:
/// 1. `--dart-define=KEY=value` (compile-time, wins for CI / release builds)
/// 2. `.env` file loaded at startup via [AppConfig.load]
/// 3. Hardcoded default (only sensible for non-secret values like BASE_URL)
class AppConfig {
  const AppConfig._();

  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Missing .env is fine for builds that pass everything via --dart-define
      // (e.g. CI release builds). Runtime getters fall back to defaults.
    }
  }

  static const String _baseUrlOverride = String.fromEnvironment('BASE_URL');
  static const String _googleMapsKeyOverride =
      String.fromEnvironment('GOOGLE_MAPS_API_KEY');
  static const String _geocodingKeyOverride =
      String.fromEnvironment('GEOCODING_API_KEY');
  static const String _routesKeyOverride =
      String.fromEnvironment('ROUTES_API_KEY');
  static const String _envOverride = String.fromEnvironment('ENV');

  static String _resolve(String compileTimeOverride, String key,
      {String fallback = ''}) {
    if (compileTimeOverride.isNotEmpty) return compileTimeOverride;
    final fromEnv = dotenv.maybeGet(key);
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    return fallback;
  }

  static String get baseUrl =>
      _resolve(_baseUrlOverride, 'BASE_URL', fallback: 'http://10.0.2.2:5082');

  static String get googleMapsApiKey =>
      _resolve(_googleMapsKeyOverride, 'GOOGLE_MAPS_API_KEY');

  /// Falls back to [googleMapsApiKey] when a dedicated key is not provided.
  static String get geocodingApiKey {
    final v = _resolve(_geocodingKeyOverride, 'GEOCODING_API_KEY');
    return v.isNotEmpty ? v : googleMapsApiKey;
  }

  static String get routesApiKey {
    final v = _resolve(_routesKeyOverride, 'ROUTES_API_KEY');
    return v.isNotEmpty ? v : googleMapsApiKey;
  }

  static String get environment =>
      _resolve(_envOverride, 'ENV', fallback: 'development');

  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';
}
