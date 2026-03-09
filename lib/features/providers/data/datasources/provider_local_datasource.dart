import 'dart:convert';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/provider_model.dart';

/// Local cache for providers (e.g. recently viewed, favorites).
abstract class ProviderLocalDataSource {
  Future<void> cacheProviders(List<ProviderModel> providers);
  Future<List<ProviderModel>> getCachedProviders();
}

class ProviderLocalDataSourceImpl implements ProviderLocalDataSource {
  static const _cacheKey = 'cached_providers';
  final LocalStorage _localStorage;

  ProviderLocalDataSourceImpl({required LocalStorage localStorage})
      : _localStorage = localStorage;

  @override
  Future<void> cacheProviders(List<ProviderModel> providers) async {
    final jsonList = providers.map((p) => p.toJson()).toList();
    await _localStorage.setString(_cacheKey, json.encode(jsonList));
  }

  @override
  Future<List<ProviderModel>> getCachedProviders() async {
    final jsonString = _localStorage.getString(_cacheKey);
    if (jsonString == null) {
      throw const CacheException(message: 'No cached providers found');
    }
    final List<dynamic> data = json.decode(jsonString) as List<dynamic>;
    return data
        .map((json) => ProviderModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
