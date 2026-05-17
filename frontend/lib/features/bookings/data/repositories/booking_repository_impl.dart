import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/logger.dart';
import '../datasources/booking_remote_datasource.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  BookingRepositoryImpl({
    required BookingRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _networkInfo = networkInfo;

  @override
  Future<Either<Failure, BookingEntity>> createBooking({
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
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final booking = await _remoteDataSource.createBooking(
        providerId: providerId,
        scheduledAt: scheduledAt,
        notes: notes,
        serviceType: serviceType,
        address: address,
        price: price,
        timeSlot: timeSlot,
        latitude: latitude,
        longitude: longitude,
      );
      return Right(booking);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'BookingRepository:createBooking');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<BookingEntity>>> getUserBookings() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final bookings = await _remoteDataSource.getUserBookings();
      return Right(bookings);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'BookingRepository:getUserBookings');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, void>> cancelBooking(String bookingId) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await _remoteDataSource.cancelBooking(bookingId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'BookingRepository:cancelBooking');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<String>>> getBookedSlots({
    required String providerId,
    required DateTime date,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final slots = await _remoteDataSource.getBookedSlots(
        providerId: providerId,
        date: date,
      );
      return Right(slots);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'BookingRepository:getBookedSlots');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, List<BookingEntity>>> getProviderBookings() async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final bookings = await _remoteDataSource.getProviderBookings();
      return Right(bookings);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'BookingRepository:getProviderBookings');
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, void>> confirmBooking(String bookingId) =>
      _providerAction(
        bookingId,
        (id) => _remoteDataSource.confirmBooking(id),
        'confirmBooking',
      );

  @override
  Future<Either<Failure, void>> markBookingInProgress(String bookingId) =>
      _providerAction(
        bookingId,
        (id) => _remoteDataSource.markBookingInProgress(id),
        'markBookingInProgress',
      );

  @override
  Future<Either<Failure, void>> completeBooking(String bookingId) =>
      _providerAction(
        bookingId,
        (id) => _remoteDataSource.completeBooking(id),
        'completeBooking',
      );

  @override
  Future<Either<Failure, void>> providerCancelBooking(String bookingId) =>
      _providerAction(
        bookingId,
        (id) => _remoteDataSource.providerCancelBooking(id),
        'providerCancelBooking',
      );

  Future<Either<Failure, void>> _providerAction(
    String bookingId,
    Future<void> Function(String id) action,
    String label,
  ) async {
    if (!await _networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await action(bookingId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(
        message: e.message,
        statusCode: e.statusCode,
        validationErrors: e.validationErrors,
      ));
    } on NetworkException {
      return const Left(NetworkFailure());
    } catch (e, st) {
      AppLogger.error(e, st, 'BookingRepository:$label');
      return const Left(UnexpectedFailure());
    }
  }
}
