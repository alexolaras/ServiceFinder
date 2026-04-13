import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_exception_handler.dart';
import '../../domain/entities/create_provider_params.dart';
import '../../domain/entities/replace_availability_params.dart';
import '../../domain/entities/replace_services_params.dart';
import '../../domain/entities/update_provider_params.dart';
import '../models/create_provider_response_model.dart';
import '../models/my_provider_model.dart';

abstract class ProviderRegistrationRemoteDataSource {
  Future<CreateProviderResponseModel> createProvider(
      CreateProviderParams params);
  Future<MyProviderModel?> getMyProvider();
  Future<MyProviderModel> updateMyProvider(UpdateProviderParams params);
  Future<MyProviderModel> replaceMyServices(ReplaceServicesParams params);
  Future<MyProviderModel> replaceMyAvailability(
      ReplaceAvailabilityParams params);
}

class ProviderRegistrationRemoteDataSourceImpl
    implements ProviderRegistrationRemoteDataSource {
  final ApiClient _apiClient;

  ProviderRegistrationRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<CreateProviderResponseModel> createProvider(
      CreateProviderParams params) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.createProvider,
        data: params.toJson(),
      );
      return CreateProviderResponseModel.fromJson(
          response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<MyProviderModel?> getMyProvider() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.myProvider);
      return MyProviderModel.fromJson(
          response.data as Map<String, dynamic>);
    } catch (e, st) {
      if (e is DioException && e.response?.statusCode == 404) {
        return null;
      }
      return handleDioException(e, st);
    }
  }

  @override
  Future<MyProviderModel> updateMyProvider(UpdateProviderParams params) async {
    try {
      final response = await _apiClient.dio.put(
        ApiEndpoints.updateMyProvider,
        data: params.toJson(),
      );
      return MyProviderModel.fromJson(
          response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<MyProviderModel> replaceMyServices(
      ReplaceServicesParams params) async {
    try {
      final response = await _apiClient.dio.put(
        ApiEndpoints.myProviderServices,
        data: params.toJson(),
      );
      return MyProviderModel.fromJson(
          response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<MyProviderModel> replaceMyAvailability(
      ReplaceAvailabilityParams params) async {
    try {
      final response = await _apiClient.dio.put(
        ApiEndpoints.myProviderAvailability,
        data: params.toJson(),
      );
      return MyProviderModel.fromJson(
          response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }
}
