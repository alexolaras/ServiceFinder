import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/provider_filter_model.dart';
import '../models/provider_model.dart';
import '../../domain/entities/provider_filter_entity.dart';

abstract class ProviderRemoteDataSource {
  Future<List<ProviderModel>> getProviders(ProviderFilterEntity filter);
  Future<ProviderModel> getProviderDetail(String id);
  Future<List<ProviderModel>> getNearbyProviders({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? categoryId,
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
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ProviderModel> getProviderDetail(String id) async {
    try {
      final response =
          await _apiClient.dio.get(ApiEndpoints.providerById(id));
      return ProviderModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ServerException(message: e.toString());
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
          'category_id': ?categoryId,
        },
      );
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => ProviderModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
