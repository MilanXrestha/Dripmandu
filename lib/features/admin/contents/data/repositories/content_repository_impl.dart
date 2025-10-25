import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/content_entity.dart';
import '../../domain/repositories/content_repository.dart';
import '../datasources/local/content_local_datasource.dart';
import '../datasources/remote/content_remote_datasource.dart';
import '../models/content_model.dart';

class ContentRepositoryImpl implements ContentRepository {
  final ContentRemoteDataSource remoteDataSource;
  final ContentLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ContentRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<ContentEntity> getContent(String type, {bool forceRefresh = false}) async {
    try {
      // Try cache first (unless force refresh)
      if (!forceRefresh) {
        final cachedContent = await localDataSource.getCachedContent(type);
        if (cachedContent != null) {
          
          return cachedContent;
        }
      }

      // Check network connectivity
      if (await networkInfo.isConnected) {
        try {
          
          final content = await remoteDataSource.getContent(type);

          // Cache the fetched content
          await localDataSource.cacheContent(content);

          return content;
        } on ServerException catch (e) {
          

          // Try to get from cache if server request fails
          final cachedContent = await localDataSource.getCachedContent(type);
          if (cachedContent != null) {
            
            return cachedContent;
          }
          throw Exception(e.message);
        }
      } else {
        // No internet, try to get from cache
        
        final cachedContent = await localDataSource.getCachedContent(type);
        if (cachedContent != null) {
          
          return cachedContent;
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      // Final fallback to cache
      
      final cachedContent = await localDataSource.getCachedContent(type);
      if (cachedContent != null) {
        
        return cachedContent;
      }
      rethrow;
    }
  }

  @override
  Future<bool> updateContent(ContentEntity content) async {
    if (await networkInfo.isConnected) {
      try {
        final contentModel = ContentModel.fromEntity(content);
        final success = await remoteDataSource.updateContent(contentModel);

        if (success) {
          // Update the cache with the new content
          await localDataSource.cacheContent(contentModel);
        }

        return success;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<List<ContentEntity>> getAllContents() async {
    try {
      // Try to get all cached content first
      final cachedContent = await localDataSource.getAllCachedContent();

      if (cachedContent.isNotEmpty && !(await networkInfo.isConnected)) {
        
        return cachedContent.values.toList();
      }

      // Fetch from API if online
      if (await networkInfo.isConnected) {
        try {
          
          // Note: You'll need to implement getAllContents in remote datasource
          // For now, return cached content
          return cachedContent.values.toList();
        } catch (e) {
          
          return cachedContent.values.toList();
        }
      }

      return cachedContent.values.toList();
    } catch (e) {
      
      return [];
    }
  }
}