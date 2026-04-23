import 'package:equatable/equatable.dart';

class ActiveBookingTrackingState extends Equatable {
  final Set<String> trackedProviderIds;

  const ActiveBookingTrackingState({
    this.trackedProviderIds = const {},
  });

  @override
  List<Object?> get props => [trackedProviderIds];
}
