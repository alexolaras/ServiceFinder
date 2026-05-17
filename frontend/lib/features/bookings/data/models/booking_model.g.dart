// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookingModel _$BookingModelFromJson(Map<String, dynamic> json) => BookingModel(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  providerId: json['provider_id'] as String,
  providerName: json['provider_name'] as String,
  categoryName: json['category_name'] as String,
  scheduledAt: DateTime.parse(json['scheduled_at'] as String),
  status: $enumDecode(_$BookingStatusEnumMap, json['status']),
  notes: json['notes'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  providerAvatarUrl: json['provider_avatar_url'] as String?,
  serviceType: json['service_type'] as String?,
  address: json['address'] as String?,
  price: (json['price'] as num?)?.toDouble(),
  timeSlot: json['time_slot'] as String?,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  customerName: json['customer_name'] as String?,
  customerAvatarUrl: json['customer_avatar_url'] as String?,
);

Map<String, dynamic> _$BookingModelToJson(BookingModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'provider_id': instance.providerId,
      'provider_name': instance.providerName,
      'category_name': instance.categoryName,
      'scheduled_at': instance.scheduledAt.toIso8601String(),
      'status': _$BookingStatusEnumMap[instance.status]!,
      'notes': instance.notes,
      'created_at': instance.createdAt.toIso8601String(),
      'provider_avatar_url': instance.providerAvatarUrl,
      'service_type': instance.serviceType,
      'address': instance.address,
      'price': instance.price,
      'time_slot': instance.timeSlot,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'customer_name': instance.customerName,
      'customer_avatar_url': instance.customerAvatarUrl,
    };

const _$BookingStatusEnumMap = {
  BookingStatus.pending: 'pending',
  BookingStatus.confirmed: 'confirmed',
  BookingStatus.inProgress: 'inProgress',
  BookingStatus.completed: 'completed',
  BookingStatus.cancelled: 'cancelled',
};
