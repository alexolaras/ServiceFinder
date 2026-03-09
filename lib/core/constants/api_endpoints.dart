/// Centralized API endpoint paths used by data sources.
class ApiEndpoints {
  const ApiEndpoints._();

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';

  // Categories
  static const String categories = '/categories';

  // Providers
  static const String providers = '/providers';
  static String providerById(String id) => '/providers/$id';
  static const String nearbyProviders = '/providers/nearby';

  // Bookings
  static const String bookings = '/bookings';
  static String bookingById(String id) => '/bookings/$id';
  static String cancelBooking(String id) => '/bookings/$id/cancel';

  // Profile
  static const String profile = '/profile';
  static const String updateProfile = '/profile';
}
