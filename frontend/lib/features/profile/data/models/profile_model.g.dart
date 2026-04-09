// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileModel _$ProfileModelFromJson(Map<String, dynamic> json) => ProfileModel(
  id: json['id'] as String,
  name: json['name'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  address: json['address'] as String?,
  role: json['role'] as String? ?? 'Customer',
  location: json['location'] as String?,
  totalBookings: (json['total_bookings'] as num?)?.toInt() ?? 0,
  providersSaved: (json['providers_saved'] as num?)?.toInt() ?? 0,
  reviewsGiven: (json['reviews_given'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ProfileModelToJson(ProfileModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'avatar_url': instance.avatarUrl,
      'address': instance.address,
      'role': instance.role,
      'location': instance.location,
      'total_bookings': instance.totalBookings,
      'providers_saved': instance.providersSaved,
      'reviews_given': instance.reviewsGiven,
    };
