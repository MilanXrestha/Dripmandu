import '../../../../admin/banners/domain/entities/banner_entity.dart';
import '../../../../admin/banners/domain/repositories/banner_repository.dart';

class CustomerBannerUseCases {
  final BannerRepository repository;

  CustomerBannerUseCases(this.repository);

  Future<List<BannerEntity>> getActiveBanners({bool forceRefresh = false}) async {
    // We could implement force refresh logic here if needed
    return await repository.getBanners();
  }

  Future<BannerEntity> getBannerById(String id) async {
    return await repository.getBannerById(id);
  }
}