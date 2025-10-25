import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/short_entity.dart';
import '../../domain/repositories/customer_shorts_repository.dart';
import '../datasources/local/shorts_local_datasource.dart';
import '../datasources/remote/shorts_remote_datasource.dart';

/// Implementation of shorts repository with offline support
/// Coordinates between remote API and local cache
class CustomerShortsRepositoryImpl implements CustomerShortsRepository {
  final ShortsRemoteDataSource remoteDataSource;
  final ShortsLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  CustomerShortsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<CustomerShortEntity>> getShorts({
    int limit = 10,
    int offset = 0,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final shorts = await remoteDataSource.getShorts(
          limit: limit,
          offset: offset,
        );

        // Cache only first page to avoid excessive storage usage
        if (offset == 0) {
          await localDataSource.cacheShorts(shorts);
        }

        return shorts;
      } on ServerException catch (e) {
        // Return cached data if available when server fails
        if (offset == 0) {
          final cachedShorts = await localDataSource.getCachedShorts();
          if (cachedShorts.isNotEmpty) {
            return cachedShorts;
          }
        }
        throw Exception(e.message);
      }
    } else {
      // Offline mode - serve from cache
      if (offset == 0) {
        final cachedShorts = await localDataSource.getCachedShorts();
        if (cachedShorts.isNotEmpty) {
          return cachedShorts;
        }
      }
      throw Exception('No internet connection');
    }
  }

  @override
  Future<CustomerShortEntity> getShortById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.getShortById(id);
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      // Attempt to find in cache when offline
      final cachedShorts = await localDataSource.getCachedShorts();
      try {
        return cachedShorts.firstWhere((s) => s.id == id);
      } catch (_) {
        throw Exception('Short not found offline');
      }
    }
  }

  @override
  Future<bool> likeShort(String id) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.likeShort(id);
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('Cannot like short offline');
    }
  }

  @override
  Future<bool> incrementViewCount(String id) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.incrementViewCount(id);
      } catch (e) {
        // View count is non-critical, fail silently
        return false;
      }
    }
    return false;
  }

  @override
  Future<List<CustomerShortEntity>> getDownloadedShorts() async {
    return await localDataSource.getDownloadedShorts();
  }
}
