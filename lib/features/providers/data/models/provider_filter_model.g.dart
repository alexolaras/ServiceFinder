// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider_filter_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProviderFilterModel _$ProviderFilterModelFromJson(Map<String, dynamic> json) =>
    ProviderFilterModel(
      categoryId: json['category_id'] as String?,
      maxDistanceKm: (json['max_distance_km'] as num?)?.toDouble(),
      minRating: (json['min_rating'] as num?)?.toDouble(),
      availableOnly: json['available_only'] as bool?,
      searchQuery: json['search_query'] as String?,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['page_size'] as num?)?.toInt() ?? 20,
    );

Map<String, dynamic> _$ProviderFilterModelToJson(
  ProviderFilterModel instance,
) => <String, dynamic>{
  'category_id': instance.categoryId,
  'max_distance_km': instance.maxDistanceKm,
  'min_rating': instance.minRating,
  'available_only': instance.availableOnly,
  'search_query': instance.searchQuery,
  'page': instance.page,
  'page_size': instance.pageSize,
};
