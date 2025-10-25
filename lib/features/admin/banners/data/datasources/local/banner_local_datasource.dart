import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../../../../core/utils/proto_serializer.dart';
import '../../models/banner_model.dart';
import '../../../../../../../generated/protos/banner.pb.dart';

/// Local data source interface for banner caching operations
abstract class BannerLocalDataSource {
  /// Retrieves cached banners from local storage
  Future<List<BannerModel>> getCachedBanners();

  /// Saves banners to local cache
  Future<void> cacheBanners(List<BannerModel> banners);

  /// Clears all cached banner data
  Future<void> clearCachedBanners();

  /// Checks if valid cached data exists
  bool hasCachedData();
}

/// Hive-based implementation using Protocol Buffers serialization
class BannerLocalDataSourceImpl implements BannerLocalDataSource {
  @override
  Future<List<BannerModel>> getCachedBanners() async {
    try {
      // Check if valid cache exists
      if (!hasCachedData()) {
        return [];
      }

      // Retrieve Protocol Buffer wrapper from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.bannersBoxName,
        (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        return [];
      }

      // Deserialize Protocol Buffer data
      final banners =
          ProtoSerializer.deserializeList<Banner, BannerListResponse>(
            wrapper,
            BannerListResponse.fromBuffer,
            (container) => container.banners,
          );

      // Convert to domain models
      final result = banners.map((pb) => BannerModel.fromProto(pb)).toList();

      return result;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> cacheBanners(List<BannerModel> banners) async {
    try {
      // Convert models to Protocol Buffer messages
      final protoList = banners.map((banner) => banner.toProto()).toList();

      // Create container message
      final listResponse = BannerListResponse();
      listResponse.banners.addAll(protoList);

      // Serialize and wrap for storage
      final wrapper = ProtoBufferWrapper(listResponse.writeToBuffer());

      // Save to Hive as single entity
      await HiveManager.saveSingleEntity(
        HiveManager.bannersBoxName,
        wrapper,
        (wrapper) => wrapper.toJson(),
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> clearCachedBanners() async {
    try {
      await HiveManager.clearBox(HiveManager.bannersBoxName);
    } catch (e) {
      // Silently handle clearing errors
    }
  }

  @override
  bool hasCachedData() {
    // Check existence and validity
    return HiveManager.hasData(HiveManager.bannersBoxName) &&
        HiveManager.isDataValid(HiveManager.bannersBoxName);
  }
}
