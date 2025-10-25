import '../../../../admin/categories/domain/entities/category_entity.dart';
import '../../../../admin/categories/domain/repositories/category_repository.dart';
import '../../../../admin/categories/data/datasources/local/category_local_datasource.dart';
import '../../../../admin/categories/data/datasources/remote/category_remote_datasource.dart';
import '../../../../../core/network/network_info.dart';
import '../../../../../core/error/exceptions.dart';

class CustomerCategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource remoteDataSource;
  final CategoryLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  CustomerCategoryRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<CategoryEntity>> getCategories() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final categories = await remoteDataSource.getCategories();
          

          // Filter categories for customer display
          final filteredCategories = categories.where((category) =>
          category.imageUrl.isNotEmpty &&
              (category.nameEn.isNotEmpty || category.nameNp.isNotEmpty)
          ).toList();

          

          // Cache the data for offline access
          await localDataSource.cacheCategories(filteredCategories);
          return filteredCategories;
        } on ServerException catch (e) {
          

          // If server error, try to get cached data
          final cachedCategories = await localDataSource.getCachedCategories();
          if (cachedCategories.isNotEmpty) {
            
            return _filterCategoriesForCustomer(cachedCategories);
          }
          throw Exception(e.message);
        }
      } else {
        

        // No internet, get cached data
        final cachedCategories = await localDataSource.getCachedCategories();
        if (cachedCategories.isNotEmpty) {
          
          return _filterCategoriesForCustomer(cachedCategories);
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      

      // Last resort - try to get any cached data
      try {
        final cachedCategories = await localDataSource.getCachedCategories();
        if (cachedCategories.isNotEmpty) {
          
          return _filterCategoriesForCustomer(cachedCategories);
        }
      } catch (_) {}

      rethrow;
    }
  }

  List<CategoryEntity> _filterCategoriesForCustomer(List<CategoryEntity> categories) {
    return categories.where((category) =>
    category.imageUrl.isNotEmpty &&
        (category.nameEn.isNotEmpty || category.nameNp.isNotEmpty)
    ).toList();
  }

  @override
  Future<CategoryEntity> getCategoryById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final category = await remoteDataSource.getCategoryById(id);
        return category;
      } on ServerException catch (e) {
        // Try to find in cached data
        final cachedCategories = await localDataSource.getCachedCategories();
        try {
          final category = cachedCategories.firstWhere((cat) => cat.id == id);
          return category;
        } catch (_) {
          throw Exception(e.message);
        }
      }
    } else {
      // Try to find in cached data
      final cachedCategories = await localDataSource.getCachedCategories();
      try {
        final category = cachedCategories.firstWhere((cat) => cat.id == id);
        return category;
      } catch (_) {
        throw Exception('No internet connection and category not found in cache');
      }
    }
  }

  // Customer app doesn't need these methods, so provide minimal implementations
  @override
  Future<CategoryEntity> createCategory(CategoryEntity category) async {
    throw UnsupportedError('Create category not supported in customer app');
  }

  @override
  Future<CategoryEntity> updateCategory(CategoryEntity category) async {
    throw UnsupportedError('Update category not supported in customer app');
  }

  @override
  Future<bool> deleteCategory(String id) async {
    throw UnsupportedError('Delete category not supported in customer app');
  }
}