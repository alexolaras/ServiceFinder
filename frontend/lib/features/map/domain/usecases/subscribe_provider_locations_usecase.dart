import '../../data/datasources/location_signalr_service.dart';
import '../repositories/location_repository.dart';

/// Provides access to the real-time stream of provider location updates
/// from the LocationHub SignalR connection.
class SubscribeProviderLocationsUseCase {
  final LocationRepository _repository;

  SubscribeProviderLocationsUseCase(this._repository);

  Stream<ProviderLocationUpdate> call() {
    return _repository.providerLocationUpdates;
  }
}
