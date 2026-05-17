import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_exception_handler.dart';
import '../models/booking_model.dart';

abstract class BookingRemoteDataSource {
  Future<BookingModel> createBooking({
    required String providerId,
    required DateTime scheduledAt,
    String? notes,
    String? serviceType,
    String? address,
    double? price,
    String? timeSlot,
    double? latitude,
    double? longitude,
  });

  Future<List<BookingModel>> getUserBookings();

  Future<void> cancelBooking(String bookingId);

  Future<List<String>> getBookedSlots({
    required String providerId,
    required DateTime date,
  });

  Future<List<BookingModel>> getProviderBookings();

  Future<void> confirmBooking(String bookingId);

  Future<void> markBookingInProgress(String bookingId);

  Future<void> completeBooking(String bookingId);

  Future<void> providerCancelBooking(String bookingId);
}

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final ApiClient _apiClient;

  BookingRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<BookingModel> createBooking({
    required String providerId,
    required DateTime scheduledAt,
    String? notes,
    String? serviceType,
    String? address,
    double? price,
    String? timeSlot,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.bookings,
        data: {
          'provider_id': providerId,
          'scheduled_at': scheduledAt.toIso8601String(),
          if (notes != null) 'notes': notes,
          if (serviceType != null) 'service_type': serviceType,
          if (address != null) 'address': address,
          if (price != null) 'price': price,
          if (timeSlot != null) 'time_slot': timeSlot,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
        },
      );
      return BookingModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<List<BookingModel>> getUserBookings() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.bookings);
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => BookingModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    try {
      await _apiClient.dio.post(ApiEndpoints.cancelBooking(bookingId));
    } catch (e, st) {
      handleDioException(e, st);
    }
  }

  @override
  Future<List<String>> getBookedSlots({
    required String providerId,
    required DateTime date,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        ApiEndpoints.bookedSlots(providerId),
        queryParameters: {
          'date': '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        },
      );
      final List<dynamic> data = response.data as List<dynamic>;
      return data.map((e) => e.toString()).toList();
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<List<BookingModel>> getProviderBookings() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.myProviderBookings);
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => BookingModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<void> confirmBooking(String bookingId) async {
    try {
      await _apiClient.dio.post(ApiEndpoints.confirmMyProviderBooking(bookingId));
    } catch (e, st) {
      handleDioException(e, st);
    }
  }

  @override
  Future<void> markBookingInProgress(String bookingId) async {
    try {
      await _apiClient.dio.post(ApiEndpoints.startMyProviderBooking(bookingId));
    } catch (e, st) {
      handleDioException(e, st);
    }
  }

  @override
  Future<void> completeBooking(String bookingId) async {
    try {
      await _apiClient.dio.post(ApiEndpoints.completeMyProviderBooking(bookingId));
    } catch (e, st) {
      handleDioException(e, st);
    }
  }

  @override
  Future<void> providerCancelBooking(String bookingId) async {
    try {
      await _apiClient.dio.post(ApiEndpoints.cancelMyProviderBooking(bookingId));
    } catch (e, st) {
      handleDioException(e, st);
    }
  }
}
