import '../../../../../../core/storage/local/hive_manager.dart';
import '../../models/customer_short_model.dart';

/// Contract for local shorts data operations
/// Handles caching and offline access to shorts content
abstract class ShortsLocalDataSource {
  /// Retrieves cached shorts from local storage
  Future<List<CustomerShortModel>> getCachedShorts();

  /// Saves shorts to cache for offline access
  Future<void> cacheShorts(List<CustomerShortModel> shorts);

  /// Marks a short as downloaded with its local file path
  Future<void> markAsDownloaded(String shortId, String localPath);

  /// Retrieves only the shorts that have been downloaded
  Future<List<CustomerShortModel>> getDownloadedShorts();
}

/// Implementation of shorts local data source using Hive storage
class ShortsLocalDataSourceImpl implements ShortsLocalDataSource {
  @override
  Future<List<CustomerShortModel>> getCachedShorts() async {
    try {
      return await HiveManager.getEntities<CustomerShortModel>(
        HiveManager.shortsBoxName,
        (json) => CustomerShortModel.fromJson(json),
      );
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> cacheShorts(List<CustomerShortModel> shorts) async {
    try {
      await HiveManager.saveEntities<CustomerShortModel>(
        HiveManager.shortsBoxName,
        shorts,
        (short) => (short as CustomerShortModel).toJson(),
      );
    } catch (e) {
      // Silently handle cache errors
    }
  }

  @override
  Future<void> markAsDownloaded(String shortId, String localPath) async {
    try {
      final shorts = await getCachedShorts();
      final index = shorts.indexWhere((s) => s.id == shortId);

      if (index != -1) {
        // Create updated short with download information
        final updatedShort = CustomerShortModel(
          id: shorts[index].id,
          title: shorts[index].title,
          description: shorts[index].description,
          videoUrl: shorts[index].videoUrl,
          thumbnailUrl: shorts[index].thumbnailUrl,
          viewCount: shorts[index].viewCount,
          likeCount: shorts[index].likeCount,
          isLiked: shorts[index].isLiked,
          productId: shorts[index].productId,
          productName: shorts[index].productName,
          price: shorts[index].price,
          discountPrice: shorts[index].discountPrice,
          productImage: shorts[index].productImage,
          createdAt: shorts[index].createdAt,
          updatedAt: shorts[index].updatedAt,
          isDownloaded: true,
          localVideoPath: localPath,
        );

        shorts[index] = updatedShort;
        await cacheShorts(shorts);
      }
    } catch (e) {
      // Silently handle marking errors
    }
  }

  @override
  Future<List<CustomerShortModel>> getDownloadedShorts() async {
    try {
      final shorts = await getCachedShorts();
      return shorts.where((s) => s.isDownloaded).toList();
    } catch (e) {
      return [];
    }
  }
}
