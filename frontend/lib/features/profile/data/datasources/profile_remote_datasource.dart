import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/dio_exception_handler.dart';
import '../models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateProfile({
    String? name,
    String? phone,
    String? address,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ApiClient _apiClient;

  ProfileRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<ProfileModel> getProfile() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.profile);
      return ProfileModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }

  @override
  Future<ProfileModel> updateProfile({
    String? name,
    String? phone,
    String? address,
  }) async {
    try {
      final response = await _apiClient.dio.patch(
        ApiEndpoints.updateProfile,
        data: {
          if (name != null) 'name': name,
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
        },
      );
      return ProfileModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e, st) {
      return handleDioException(e, st);
    }
  }
}
