import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/shorts_entity.dart';
import '../../domain/repositories/shorts_repository.dart';
import '../datasources/local/short_local_datasource.dart';
import '../datasources/remote/shorts_remote_datasource.dart';
import '../models/shorts_model.dart';

class ShortRepositoryImpl implements ShortRepository {
  final ShortRemoteDataSource remoteDataSource;
  final ShortLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ShortRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<ShortEntity>> getShorts() async {
    if (await networkInfo.isConnected) {
      try {
        // Fetch ALL shorts without limit
        final shorts = await remoteDataSource.getShorts(limit: 1000); // High limit to get all
        

        await localDataSource.cacheShorts(shorts);
        return shorts;
      } on ServerException catch (e) {
        
        final cachedShorts = await localDataSource.getCachedShorts();
        if (cachedShorts.isNotEmpty) {
          return cachedShorts;
        }
        throw Exception(e.message);
      }
    } else {
      
      final cachedShorts = await localDataSource.getCachedShorts();
      if (cachedShorts.isNotEmpty) {
        return cachedShorts;
      }
      throw Exception('No internet connection and no cached data available');
    }
  }

  @override
  Future<ShortEntity> getShortById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final short = await remoteDataSource.getShortById(id);
        return short;
      } on ServerException catch (e) {
        final cachedShorts = await localDataSource.getCachedShorts();
        try {
          final short = cachedShorts.firstWhere((s) => s.id == id);
          return short;
        } catch (_) {
          throw Exception(e.message);
        }
      }
    } else {
      final cachedShorts = await localDataSource.getCachedShorts();
      try {
        final short = cachedShorts.firstWhere((s) => s.id == id);
        return short;
      } catch (_) {
        throw Exception('No internet connection and short not found in cache');
      }
    }
  }

  @override
  Future<ShortEntity> createShort(ShortEntity short) async {
    if (await networkInfo.isConnected) {
      try {
        final ShortModel shortModel = ShortModel.fromEntity(short);
        final createdShort = await remoteDataSource.createShort(shortModel);

        // Update cache
        final cachedShorts = await localDataSource.getCachedShorts();
        cachedShorts.add(createdShort);
        await localDataSource.cacheShorts(cachedShorts);

        return createdShort;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<ShortEntity> updateShort(ShortEntity short) async {
    if (await networkInfo.isConnected) {
      try {
        final ShortModel shortModel = ShortModel.fromEntity(short);
        final updatedShort = await remoteDataSource.updateShort(shortModel);

        // Update cache
        final cachedShorts = await localDataSource.getCachedShorts();
        final index = cachedShorts.indexWhere((s) => s.id == short.id);
        if (index != -1) {
          cachedShorts[index] = updatedShort;
          await localDataSource.cacheShorts(cachedShorts);
        }

        return updatedShort;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<bool> deleteShort(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.deleteShort(id);

        // Update cache
        final cachedShorts = await localDataSource.getCachedShorts();
        cachedShorts.removeWhere((s) => s.id == id);
        await localDataSource.cacheShorts(cachedShorts);

        return result;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }
}