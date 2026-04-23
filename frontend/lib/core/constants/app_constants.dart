class AppConstants {
  const AppConstants._();

  static const String appName = 'ServiceFinder';

  // Chișinău, Moldova — ultimate fallback when no GPS and no cached location.
  static const double defaultLatitude = 47.0105;
  static const double defaultLongitude = 28.8638;
  static const double defaultMapZoom = 14.0;
  static const double nearbyRadiusKm = 10.0;

  static const int defaultPageSize = 20;

  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String cachedUserKey = 'cached_user';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String lastKnownLatKey = 'last_known_lat';
  static const String lastKnownLngKey = 'last_known_lng';
}
