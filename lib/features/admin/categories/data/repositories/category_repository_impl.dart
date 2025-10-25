import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/local/category_local_datasource.dart';
import '../datasources/remote/category_remote_datasource.dart';
import '../models/category_model.dart';

/// Implementation of the [CategoryRepository] interface for managing category data.
///
/// Handles category operations by interacting with remote and local data sources,
/// with logic to prioritize network data when available and fall back to cached data
/// when offline.
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource remoteDataSource;
  final CategoryLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  /// Constructor that initializes the data sources and network info.
  CategoryRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<CategoryEntity>> getCategories() async {
    // Check for network connectivity
    if (await networkInfo.isConnected) {
      try {
        // Fetch categories from remote data source
        final categories = await remoteDataSource.getCategories();
        // Cache the fetched categories for offline access
        await localDataSource.cacheCategories(categories);
        return categories;
      } on ServerException catch (e) {
        // Fall back to cached categories on server error
        final cachedCategories = await localDataSource.getCachedCategories();
        if (cachedCategories.isNotEmpty) {
          return cachedCategories;
        }
        throw Exception(e.message);
      }
    } else {
      // No internet; retrieve cached categories
      final cachedCategories = await localDataSource.getCachedCategories();
      if (cachedCategories.isNotEmpty) {
        return cachedCategories;
      }
      throw Exception('No internet connection and no cached data available');
    }
  }

  @override
  Future<CategoryEntity> getCategoryById(String id) async {
    // Check for network connectivity
    if (await networkInfo.isConnected) {
      try {
        // Fetch category by ID from remote data source
        final category = await remoteDataSource.getCategoryById(id);
        return category;
      } on ServerException catch (e) {
        // Fall back to cached categories on server error
        final cachedCategories = await localDataSource.getCachedCategories();
        try {
          final category = cachedCategories.firstWhere((cat) => cat.id == id);
          return category;
        } catch (_) {
          throw Exception(e.message);
        }
      }
    } else {
      // No internet; search cached categories
      final cachedCategories = await localDataSource.getCachedCategories();
      try {
        final category = cachedCategories.firstWhere((cat) => cat.id == id);
        return category;
      } catch (_) {
        throw Exception(
          'No internet connection and category not found in cache',
        );
      }
    }
  }

  @override
  Future<CategoryEntity> createCategory(CategoryEntity category) async {
    // Require network connectivity for create operations
    if (await networkInfo.isConnected) {
      try {
        // Convert entity to model and create category via remote data source
        final CategoryModel categoryModel = CategoryModel.fromEntity(category);
        final createdCategory = await remoteDataSource.createCategory(
          categoryModel,
        );

        // Update cache with the new category
        final cachedCategories = await localDataSource.getCachedCategories();
        cachedCategories.add(createdCategory);
        await localDataSource.cacheCategories(cachedCategories);

        return createdCategory;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<CategoryEntity> updateCategory(CategoryEntity category) async {
    // Require network connectivity for update operations
    if (await networkInfo.isConnected) {
      try {
        // Convert entity to model and update category via remote data source
        final CategoryModel categoryModel = CategoryModel.fromEntity(category);
        final updatedCategory = await remoteDataSource.updateCategory(
          categoryModel,
        );

        // Update cache with the modified category
        final cachedCategories = await localDataSource.getCachedCategories();
        final index = cachedCategories.indexWhere(
          (cat) => cat.id == category.id,
        );
        if (index != -1) {
          cachedCategories[index] = updatedCategory;
          await localDataSource.cacheCategories(cachedCategories);
        }

        return updatedCategory;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<bool> deleteCategory(String id) async {
    // Require network connectivity for delete operations
    if (await networkInfo.isConnected) {
      try {
        // Delete category via remote data source
        final result = await remoteDataSource.deleteCategory(id);

        // Update cache by removing the deleted category
        final cachedCategories = await localDataSource.getCachedCategories();
        cachedCategories.removeWhere((cat) => cat.id == id);
        await localDataSource.cacheCategories(cachedCategories);

        return result;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }
}
