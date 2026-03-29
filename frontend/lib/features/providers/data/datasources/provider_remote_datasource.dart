import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_exception_handler.dart';
import '../models/provider_filter_model.dart';
import '../models/provider_model.dart';
import '../../domain/entities/provider_filter_entity.dart';

abstract class ProviderRemoteDataSource {
  Future<List<ProviderModel>> getProviders(ProviderFilterEntity filter);
  Future<ProviderModel> getProviderDetail(
    String id, {
    double? latitude,
    double? longitude,
  });
  Future<List<ProviderModel>> getNearbyProviders({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? categoryId,
  });
  Future<void> updateProviderLocation({
    required double latitude,
    required double longitude,
  });
}

class ProviderRemoteDataSourceImpl implements ProviderRemoteDataSource {
  final ApiClient _apiClient;

  ProviderRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<List<ProviderModel>> getProviders(
    ProviderFilterEntity filter,
  ) async {
    try {
      final queryParams =
          ProviderFilterModel.fromEntity(filter).toQueryParameters();
      final response = await _apiClient.dio.get(
        ApiEndpoints.providers,
        queryParameters: queryParams,
      );
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => ProviderModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<ProviderModel> getProviderDetail(
    String id, {
    double? latitude,
    double? longitude,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        ApiEndpoints.providerById(id),
        queryParameters: {
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
        },
      );
      return ProviderModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<List<ProviderModel>> getNearbyProviders({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? categoryId,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        ApiEndpoints.nearbyProviders,
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'radius_km': radiusKm,
          if (categoryId != null) 'category_id': categoryId,
        },
      );
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => ProviderModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<void> updateProviderLocation({
    required double latitude,
    required double longitude,
  }) async {
    try {
      await _apiClient.dio.patch(
        ApiEndpoints.updateProviderLocation,
        data: {
          'latitude': latitude,
          'longitude': longitude,
        },
      );
    } catch (e, st) {
      handleDioException(e, st);
    }
  }
}
