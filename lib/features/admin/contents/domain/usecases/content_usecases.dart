import '../entities/content_entity.dart';
import '../repositories/content_repository.dart';
import '../../data/datasources/local/content_local_datasource.dart';

class ContentUseCases {
  final ContentRepository repository;
  final ContentLocalDataSource localDataSource;

  ContentUseCases({required this.repository, required this.localDataSource});

  /// Get content with caching support
  Future<ContentEntity> getContent(
    String type, {
    bool forceRefresh = false,
  }) async {
    return await repository.getContent(type, forceRefresh: forceRefresh);
  }

  /// Update content
  Future<bool> updateContent(ContentEntity content) async {
    return await repository.updateContent(content);
  }

  /// Get all contents
  Future<List<ContentEntity>> getAllContents() async {
    return await repository.getAllContents();
  }

  /// Clear cache for specific content type
  Future<void> clearCache(String type) async {
    await localDataSource.clearCachedContent(type);
  }

  /// Check if has valid cached data
  bool hasValidCache(String type) {
    return localDataSource.hasValidCachedData(type);
  }
}
