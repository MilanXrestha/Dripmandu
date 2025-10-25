import 'dart:typed_data';
import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../../../../core/utils/proto_serializer.dart';
import '../../models/category_model.dart';
import '../../../../../../../generated/protos/category.pb.dart';

/// Abstract interface for local category data source operations.
///
/// Defines methods for managing category data in local storage, including caching,
/// retrieval, and clearing operations.
abstract class CategoryLocalDataSource {
  /// Retrieves the list of cached categories.
  Future<List<CategoryModel>> getCachedCategories();

  /// Caches a list of categories.
  Future<void> cacheCategories(List<CategoryModel> categories);

  /// Clears all cached categories.
  Future<void> clearCachedCategories();

  /// Checks if valid cached category data exists.
  bool hasCachedData();
}

/// Implementation of the [CategoryLocalDataSource] interface using Hive for local storage.
class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {
  @override
  Future<List<CategoryModel>> getCachedCategories() async {
    try {
      // Check if valid cached data exists
      if (!hasCachedData()) {
        return [];
      }

      // Retrieve binary data from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.categoriesBoxName,
        (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        return [];
      }

      // Deserialize categories from Protocol Buffer
      final categories =
          ProtoSerializer.deserializeList<Category, CategoryListResponse>(
            wrapper,
            CategoryListResponse.fromBuffer,
            (container) => container.categories,
          );

      // Convert proto messages to models
      return categories.map((pb) => CategoryModel.fromProto(pb)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> cacheCategories(List<CategoryModel> categories) async {
    try {
      // Convert models to proto messages
      final protoList = categories
          .map((category) => category.toProto())
          .toList();

      // Create container message for categories
      final listResponse = CategoryListResponse();
      listResponse.categories.addAll(protoList);

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(listResponse.writeToBuffer());

      // Save as single entity in Hive
      await HiveManager.saveSingleEntity(
        HiveManager.categoriesBoxName,
        wrapper,
        (wrapper) => wrapper.toJson(),
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> clearCachedCategories() async {
    try {
      // Clear the categories box in Hive
      await HiveManager.clearBox(HiveManager.categoriesBoxName);
    } catch (e) {
      // Ignore errors during cleanup
    }
  }

  @override
  bool hasCachedData() {
    // Check if data exists and is valid based on timestamp
    return HiveManager.hasData(HiveManager.categoriesBoxName) &&
        HiveManager.isDataValid(HiveManager.categoriesBoxName);
  }
}
