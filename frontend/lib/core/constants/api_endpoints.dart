class ApiEndpoints {
  const ApiEndpoints._();

  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  static const String categories = '/categories';

  static const String providers = '/providers';
  static String providerById(String id) => '/providers/$id';
  static const String nearbyProviders = '/providers/nearby';
  static const String updateProviderLocation = '/providers/location';
  static const String createProvider = '/providers';
  static const String myProvider = '/providers/me';
  static const String updateMyProvider = '/providers/me';
  static const String myProviderServices = '/providers/me/services';
  static const String myProviderAvailability = '/providers/me/availability';

  static const String bookings = '/bookings';
  static String bookingById(String id) => '/bookings/$id';
  static String cancelBooking(String id) => '/bookings/$id/cancel';
  static String bookedSlots(String providerId) =>
      '/bookings/providers/$providerId/booked-slots';

  static const String myProviderBookings = '/bookings/my-provider';
  static String confirmMyProviderBooking(String id) =>
      '/bookings/my-provider/$id/confirm';
  static String startMyProviderBooking(String id) =>
      '/bookings/my-provider/$id/in-progress';
  static String completeMyProviderBooking(String id) =>
      '/bookings/my-provider/$id/complete';
  static String cancelMyProviderBooking(String id) =>
      '/bookings/my-provider/$id/cancel';

  static const String profile = '/profile';
  static const String updateProfile = '/profile';

  static String providerReviews(String providerId) =>
      '/providers/$providerId/reviews';

  static const String conversations = '/messages/conversations';
  static String conversationMessages(String conversationId) =>
      '/messages/conversations/$conversationId/messages';
  static String markConversationAsRead(String conversationId) =>
      '/messages/conversations/$conversationId/read';
}
