import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/booking_entity.dart';
import '../repositories/booking_repository.dart';

class CreateBookingUseCase
    implements UseCase<BookingEntity, CreateBookingParams> {
  final BookingRepository _repository;

  CreateBookingUseCase(this._repository);

  @override
  Future<Either<Failure, BookingEntity>> call(CreateBookingParams params) {
    return _repository.createBooking(
      providerId: params.providerId,
      scheduledAt: params.scheduledAt,
      notes: params.notes,
    );
  }
}

class CreateBookingParams extends Equatable {
  final String providerId;
  final DateTime scheduledAt;
  final String? notes;

  const CreateBookingParams({
    required this.providerId,
    required this.scheduledAt,
    this.notes,
  });

  @override
  List<Object?> get props => [providerId, scheduledAt, notes];
}
