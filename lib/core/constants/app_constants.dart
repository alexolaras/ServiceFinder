/// Global application constants.
class AppConstants {
  const AppConstants._();

  static const String appName = 'ServiceFinder';

  // Map defaults
  static const double defaultLatitude = 0.0;
  static const double defaultLongitude = 0.0;
  static const double defaultMapZoom = 14.0;
  static const double nearbyRadiusKm = 10.0;

  // Pagination
  static const int defaultPageSize = 20;

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String cachedUserKey = 'cached_user';
  static const String onboardingCompleteKey = 'onboarding_complete';
}
