import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/booking_repository.dart';

class GetBookedSlotsUseCase
    implements UseCase<List<String>, GetBookedSlotsParams> {
  final BookingRepository _repository;

  GetBookedSlotsUseCase(this._repository);

  @override
  Future<Either<Failure, List<String>>> call(GetBookedSlotsParams params) {
    return _repository.getBookedSlots(
      providerId: params.providerId,
      date: params.date,
    );
  }
}

class GetBookedSlotsParams extends Equatable {
  final String providerId;
  final DateTime date;

  const GetBookedSlotsParams({
    required this.providerId,
    required this.date,
  });

  @override
  List<Object?> get props => [providerId, date];
}
