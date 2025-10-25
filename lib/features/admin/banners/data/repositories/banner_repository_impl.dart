import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/banner_entity.dart';
import '../../domain/repositories/banner_repository.dart';
import '../datasources/local/banner_local_datasource.dart';
import '../datasources/remote/banner_remote_datasource.dart';
import '../models/banner_model.dart';

/// Implementation of banner repository with caching and offline support.
class BannerRepositoryImpl implements BannerRepository {
  final BannerRemoteDataSource remoteDataSource;
  final BannerLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  BannerRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  /// Fetches all banners with automatic caching and offline fallback.
  @override
  Future<List<BannerEntity>> getBanners() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          // Fetch from remote and cache for offline access
          final banners = await remoteDataSource.getBanners();
          await localDataSource.cacheBanners(banners);
          return banners;
        } on ServerException catch (e) {
          // Fallback to cache on server error
          final cachedBanners = await localDataSource.getCachedBanners();
          if (cachedBanners.isNotEmpty) {
            return cachedBanners;
          }
          throw Exception(e.message);
        }
      } else {
        // Return cached data when offline
        final cachedBanners = await localDataSource.getCachedBanners();
        if (cachedBanners.isNotEmpty) {
          return cachedBanners;
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      // Last resort - attempt to return any available cached data
      try {
        final cachedBanners = await localDataSource.getCachedBanners();
        if (cachedBanners.isNotEmpty) {
          return cachedBanners;
        }
      } catch (_) {}

      rethrow;
    }
  }

  /// Fetches a single banner by ID with cache fallback.
  @override
  Future<BannerEntity> getBannerById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final banner = await remoteDataSource.getBannerById(id);
        return banner;
      } on ServerException catch (e) {
        // Search in cached data on server error
        final cachedBanners = await localDataSource.getCachedBanners();
        try {
          final banner = cachedBanners.firstWhere((ban) => ban.id == id);
          return banner;
        } catch (_) {
          throw Exception(e.message);
        }
      }
    } else {
      // Search in cached data when offline
      final cachedBanners = await localDataSource.getCachedBanners();
      try {
        final banner = cachedBanners.firstWhere((ban) => ban.id == id);
        return banner;
      } catch (_) {
        throw Exception('No internet connection and banner not found in cache');
      }
    }
  }

  /// Creates a new banner and updates the cache.
  @override
  Future<BannerEntity> createBanner(BannerEntity banner) async {
    if (await networkInfo.isConnected) {
      try {
        final BannerModel bannerModel = BannerModel.fromEntity(banner);
        final createdBanner = await remoteDataSource.createBanner(bannerModel);

        // Add newly created banner to cache
        final cachedBanners = await localDataSource.getCachedBanners();
        cachedBanners.add(createdBanner);
        await localDataSource.cacheBanners(cachedBanners);

        return createdBanner;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  /// Updates an existing banner and syncs with cache.
  @override
  Future<BannerEntity> updateBanner(BannerEntity banner) async {
    if (await networkInfo.isConnected) {
      try {
        final BannerModel bannerModel = BannerModel.fromEntity(banner);
        final updatedBanner = await remoteDataSource.updateBanner(bannerModel);

        // Update banner in cache
        final cachedBanners = await localDataSource.getCachedBanners();
        final index = cachedBanners.indexWhere((ban) => ban.id == banner.id);
        if (index != -1) {
          cachedBanners[index] = updatedBanner;
          await localDataSource.cacheBanners(cachedBanners);
        }

        return updatedBanner;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  /// Deletes a banner and removes it from cache.
  @override
  Future<bool> deleteBanner(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.deleteBanner(id);

        // Remove banner from cache
        final cachedBanners = await localDataSource.getCachedBanners();
        cachedBanners.removeWhere((ban) => ban.id == id);
        await localDataSource.cacheBanners(cachedBanners);

        return result;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }
}
