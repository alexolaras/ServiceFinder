class ApiEndpoints {
  const ApiEndpoints._();

  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';

  static const String categories = '/categories';

  static const String providers = '/providers';
  static String providerById(String id) => '/providers/$id';
  static const String nearbyProviders = '/providers/nearby';

  static const String bookings = '/bookings';
  static String bookingById(String id) => '/bookings/$id';
  static String cancelBooking(String id) => '/bookings/$id/cancel';
  static String bookedSlots(String providerId) =>
      '/bookings/providers/$providerId/booked-slots';

  static const String profile = '/profile';
  static const String updateProfile = '/profile';
}
