import 'package:equatable/equatable.dart';

/// Domain entity representing a booking.
class BookingEntity extends Equatable {
  final String id;
  final String userId;
  final String providerId;
  final String providerName;
  final String categoryName;
  final DateTime scheduledAt;
  final BookingStatus status;
  final String? notes;
  final DateTime createdAt;

  // Extended fields from Figma design
  final String? providerAvatarUrl;
  final String? serviceType;
  final String? address;
  final double? price;
  final String? timeSlot;
  final double? latitude;
  final double? longitude;

  // Customer-side fields (populated only in provider views)
  final String? customerName;
  final String? customerAvatarUrl;

  const BookingEntity({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.providerName,
    required this.categoryName,
    required this.scheduledAt,
    required this.status,
    this.notes,
    required this.createdAt,
    this.providerAvatarUrl,
    this.serviceType,
    this.address,
    this.price,
    this.timeSlot,
    this.latitude,
    this.longitude,
    this.customerName,
    this.customerAvatarUrl,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        providerId,
        providerName,
        categoryName,
        scheduledAt,
        status,
        notes,
        createdAt,
        providerAvatarUrl,
        serviceType,
        address,
        price,
        timeSlot,
        latitude,
        longitude,
        customerName,
        customerAvatarUrl,
      ];
}

enum BookingStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
}
