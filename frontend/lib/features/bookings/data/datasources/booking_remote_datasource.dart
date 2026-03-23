import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/booking_model.dart';

abstract class BookingRemoteDataSource {
  Future<BookingModel> createBooking({
    required String providerId,
    required DateTime scheduledAt,
    String? notes,
  });

  Future<List<BookingModel>> getUserBookings();

  Future<void> cancelBooking(String bookingId);

  Future<List<String>> getBookedSlots({
    required String providerId,
    required DateTime date,
  });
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
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.bookings,
        data: {
          'provider_id': providerId,
          'scheduled_at': scheduledAt.toIso8601String(),
          'notes': ?notes,
        },
      );
      return BookingModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ServerException(message: e.toString());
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
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    try {
      await _apiClient.dio.post(ApiEndpoints.cancelBooking(bookingId));
    } catch (e) {
      throw ServerException(message: e.toString());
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
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
