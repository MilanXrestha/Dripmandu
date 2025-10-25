import '../entities/banner_entity.dart';
import '../repositories/banner_repository.dart';

/// Use cases for banner operations. Delegates to repository layer.
class BannerUseCases {
  final BannerRepository repository;

  BannerUseCases(this.repository);

  /// Retrieves all banners.
  Future<List<BannerEntity>> getBanners() async {
    return await repository.getBanners();
  }

  /// Retrieves a specific banner by ID.
  Future<BannerEntity> getBannerById(String id) async {
    return await repository.getBannerById(id);
  }

  /// Creates a new banner.
  Future<BannerEntity> createBanner(BannerEntity banner) async {
    return await repository.createBanner(banner);
  }

  /// Updates an existing banner.
  Future<BannerEntity> updateBanner(BannerEntity banner) async {
    return await repository.updateBanner(banner);
  }

  /// Deletes a banner by ID.
  Future<bool> deleteBanner(String id) async {
    return await repository.deleteBanner(id);
  }
}
