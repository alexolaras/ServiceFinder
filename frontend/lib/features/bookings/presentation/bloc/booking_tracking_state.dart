import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum BookingTrackingStatus { idle, connecting, active, error }

class BookingTrackingState extends Equatable {
  final BookingTrackingStatus status;
  final LatLng? providerLocation;
  final DateTime? lastUpdated;
  final String? errorMessage;

  const BookingTrackingState({
    this.status = BookingTrackingStatus.idle,
    this.providerLocation,
    this.lastUpdated,
    this.errorMessage,
  });

  BookingTrackingState copyWith({
    BookingTrackingStatus? status,
    LatLng? providerLocation,
    DateTime? lastUpdated,
    String? errorMessage,
  }) {
    return BookingTrackingState(
      status: status ?? this.status,
      providerLocation: providerLocation ?? this.providerLocation,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, providerLocation, lastUpdated, errorMessage];
}
