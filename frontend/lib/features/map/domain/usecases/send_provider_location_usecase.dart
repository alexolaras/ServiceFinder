import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/location_repository.dart';

/// Sends the authenticated provider's location to the backend via REST.
class SendProviderLocationUseCase
    implements UseCase<void, ProviderLocationParams> {
  final LocationRepository _repository;

  SendProviderLocationUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(ProviderLocationParams params) {
    return _repository.sendProviderLocation(
      latitude: params.latitude,
      longitude: params.longitude,
    );
  }
}

class ProviderLocationParams extends Equatable {
  final double latitude;
  final double longitude;

  const ProviderLocationParams({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}
