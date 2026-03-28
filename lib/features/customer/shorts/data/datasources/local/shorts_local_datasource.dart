import '../../../../../../core/storage/local/hive_manager.dart';
import '../../models/customer_short_model.dart';

/// Contract for local shorts data operations
/// Handles caching and offline access to shorts content
abstract class ShortsLocalDataSource {
  /// Retrieves cached shorts from local storage
  Future<List<CustomerShortModel>> getCachedShorts();

  /// Saves shorts to cache for offline access
  Future<void> cacheShorts(List<CustomerShortModel> shorts);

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


}
