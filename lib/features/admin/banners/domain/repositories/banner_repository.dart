import '../entities/banner_entity.dart';

/// Repository interface for banner data operations.
abstract class BannerRepository {
  /// Fetches all banners.
  Future<List<BannerEntity>> getBanners();

  /// Fetches a single banner by its ID.
  Future<BannerEntity> getBannerById(String id);

  /// Creates a new banner.
  Future<BannerEntity> createBanner(BannerEntity banner);

  /// Updates an existing banner.
  Future<BannerEntity> updateBanner(BannerEntity banner);

  /// Deletes a banner by its ID. Returns true if successful.
  Future<bool> deleteBanner(String id);
}
