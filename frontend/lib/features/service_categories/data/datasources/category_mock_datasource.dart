import '../../../../core/mock_data/mock_categories.dart';
import '../models/category_model.dart';
import 'category_remote_datasource.dart';

class CategoryMockDataSource implements CategoryRemoteDataSource {
  @override
  Future<List<CategoryModel>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockCategories.all;
  }
}
