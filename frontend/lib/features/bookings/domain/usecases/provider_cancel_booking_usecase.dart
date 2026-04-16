import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/booking_repository.dart';

class ProviderCancelBookingUseCase implements UseCase<void, String> {
  final BookingRepository _repository;

  ProviderCancelBookingUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return _repository.providerCancelBooking(params);
  }
}
