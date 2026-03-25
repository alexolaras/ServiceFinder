import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/booking_entity.dart';

/// Abstract contract for the booking repository.
abstract class BookingRepository {
  Future<Either<Failure, BookingEntity>> createBooking({
    required String providerId,
    required DateTime scheduledAt,
    String? notes,
    String? serviceType,
    String? address,
    double? price,
    String? timeSlot,
  });

  Future<Either<Failure, List<BookingEntity>>> getUserBookings();

  Future<Either<Failure, void>> cancelBooking(String bookingId);

  Future<Either<Failure, List<String>>> getBookedSlots({
    required String providerId,
    required DateTime date,
  });
}
