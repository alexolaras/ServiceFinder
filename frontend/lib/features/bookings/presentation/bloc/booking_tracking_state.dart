import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum BookingTrackingStatus { idle, connecting, active, error }

class BookingTrackingState extends Equatable {
  final BookingTrackingStatus status;
  final LatLng? providerLocation;
  final LatLng? destination;
  final List<LatLng> routePoints;
  final int? etaSeconds;
  final int? distanceMeters;
  final DateTime? lastUpdated;
  final String? errorMessage;

  const BookingTrackingState({
    this.status = BookingTrackingStatus.idle,
    this.providerLocation,
    this.destination,
    this.routePoints = const [],
    this.etaSeconds,
    this.distanceMeters,
    this.lastUpdated,
    this.errorMessage,
  });

  BookingTrackingState copyWith({
    BookingTrackingStatus? status,
    LatLng? providerLocation,
    LatLng? destination,
    List<LatLng>? routePoints,
    int? etaSeconds,
    int? distanceMeters,
    DateTime? lastUpdated,
    String? errorMessage,
  }) {
    return BookingTrackingState(
      status: status ?? this.status,
      providerLocation: providerLocation ?? this.providerLocation,
      destination: destination ?? this.destination,
      routePoints: routePoints ?? this.routePoints,
      etaSeconds: etaSeconds ?? this.etaSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        providerLocation,
        destination,
        routePoints,
        etaSeconds,
        distanceMeters,
        lastUpdated,
        errorMessage,
      ];
}
