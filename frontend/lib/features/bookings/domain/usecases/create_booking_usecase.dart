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
      serviceType: params.serviceType,
      address: params.address,
      price: params.price,
      timeSlot: params.timeSlot,
      latitude: params.latitude,
      longitude: params.longitude,
    );
  }
}

class CreateBookingParams extends Equatable {
  final String providerId;
  final DateTime scheduledAt;
  final String? notes;
  final String? serviceType;
  final String? address;
  final double? price;
  final String? timeSlot;
  final double? latitude;
  final double? longitude;

  const CreateBookingParams({
    required this.providerId,
    required this.scheduledAt,
    this.notes,
    this.serviceType,
    this.address,
    this.price,
    this.timeSlot,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [
        providerId,
        scheduledAt,
        notes,
        serviceType,
        address,
        price,
        timeSlot,
        latitude,
        longitude,
      ];
}
