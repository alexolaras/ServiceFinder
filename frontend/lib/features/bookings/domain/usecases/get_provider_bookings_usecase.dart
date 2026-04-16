import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/booking_entity.dart';
import '../repositories/booking_repository.dart';

class GetProviderBookingsUseCase
    implements UseCase<List<BookingEntity>, NoParams> {
  final BookingRepository _repository;

  GetProviderBookingsUseCase(this._repository);

  @override
  Future<Either<Failure, List<BookingEntity>>> call(NoParams params) {
    return _repository.getProviderBookings();
  }
}
