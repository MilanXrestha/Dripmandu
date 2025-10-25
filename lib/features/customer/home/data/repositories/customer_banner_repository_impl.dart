import '../../../../admin/banners/domain/entities/banner_entity.dart';
import '../../../../admin/banners/domain/repositories/banner_repository.dart';
import '../../../../admin/banners/data/datasources/local/banner_local_datasource.dart';
import '../../../../admin/banners/data/datasources/remote/banner_remote_datasource.dart';
import '../../../../admin/banners/data/models/banner_model.dart';
import '../../../../../core/network/network_info.dart';
import '../../../../../core/error/exceptions.dart';

class CustomerBannerRepositoryImpl implements BannerRepository {
  final BannerRemoteDataSource remoteDataSource;
  final BannerLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  CustomerBannerRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<BannerEntity>> getBanners() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          // Use getActiveBanners for customer app (returns List<BannerModel>)
          final banners = await remoteDataSource.getActiveBanners();
          

          // Validate and filter banners (keep as BannerModel)
          final validBanners = _validateBanners(banners);

          // Cache the data for offline access
          await localDataSource.cacheBanners(validBanners);

          // Return as List<BannerEntity> (BannerModel extends BannerEntity)
          return validBanners;
        } on ServerException catch (e) {
          

          // If server error, try to get cached data
          final cachedBanners = await localDataSource.getCachedBanners();
          if (cachedBanners.isNotEmpty) {
            
            return _validateBanners(cachedBanners);
          }
          throw Exception(e.message);
        }
      } else {
        

        // No internet, get cached data
        final cachedBanners = await localDataSource.getCachedBanners();
        if (cachedBanners.isNotEmpty) {
          
          return _validateBanners(cachedBanners);
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      

      // Last resort - try to get any cached data
      try {
        final cachedBanners = await localDataSource.getCachedBanners();
        if (cachedBanners.isNotEmpty) {
          
          return _validateBanners(cachedBanners);
        }
      } catch (_) {}

      rethrow;
    }
  }

  /// Validate and filter banners for customer display
  /// Returns List<BannerModel> to maintain type consistency
  List<BannerModel> _validateBanners(List<BannerModel> banners) {
    return banners.where((banner) {
      // Must be active
      if (!banner.isActive) return false;

      // Must have image
      if (banner.imageUrl.isEmpty) return false;

      // Must have at least one title
      if (banner.titleEn.isEmpty && banner.titleNp.isEmpty) return false;

      return true;
    }).toList();
  }

  @override
  Future<BannerEntity> getBannerById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final banner = await remoteDataSource.getBannerById(id);
        return banner;
      } on ServerException catch (e) {
        // Try to find in cached data
        final cachedBanners = await localDataSource.getCachedBanners();
        try {
          final banner = cachedBanners.firstWhere((ban) => ban.id == id);
          return banner;
        } catch (_) {
          throw Exception(e.message);
        }
      }
    } else {
      // Try to find in cached data
      final cachedBanners = await localDataSource.getCachedBanners();
      try {
        final banner = cachedBanners.firstWhere((ban) => ban.id == id);
        return banner;
      } catch (_) {
        throw Exception('No internet connection and banner not found in cache');
      }
    }
  }

  // Customer app doesn't need these methods, so provide minimal implementations
  @override
  Future<BannerEntity> createBanner(BannerEntity banner) async {
    throw UnsupportedError('Create banner not supported in customer app');
  }

  @override
  Future<BannerEntity> updateBanner(BannerEntity banner) async {
    throw UnsupportedError('Update banner not supported in customer app');
  }

  @override
  Future<bool> deleteBanner(String id) async {
    throw UnsupportedError('Delete banner not supported in customer app');
  }
}