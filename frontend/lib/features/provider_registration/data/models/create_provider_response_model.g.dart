// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_provider_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateProviderResponseModel _$CreateProviderResponseModelFromJson(
  Map<String, dynamic> json,
) => CreateProviderResponseModel(
  providerId: json['provider_id'] as String,
  name: json['name'] as String,
  categoryId: json['category_id'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  description: json['description'] as String?,
  phone: json['phone'] as String?,
  bio: json['bio'] as String?,
  specialty: json['specialty'] as String?,
  tokens: TokensModel.fromJson(json['tokens'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CreateProviderResponseModelToJson(
  CreateProviderResponseModel instance,
) => <String, dynamic>{
  'provider_id': instance.providerId,
  'name': instance.name,
  'category_id': instance.categoryId,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'description': instance.description,
  'phone': instance.phone,
  'bio': instance.bio,
  'specialty': instance.specialty,
  'tokens': instance.tokens,
};

TokensModel _$TokensModelFromJson(Map<String, dynamic> json) => TokensModel(
  accessToken: json['access_token'] as String,
  refreshToken: json['refresh_token'] as String,
);

Map<String, dynamic> _$TokensModelToJson(TokensModel instance) =>
    <String, dynamic>{
      'access_token': instance.accessToken,
      'refresh_token': instance.refreshToken,
    };
