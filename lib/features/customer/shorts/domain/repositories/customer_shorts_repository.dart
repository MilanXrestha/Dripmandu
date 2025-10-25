import '../entities/short_entity.dart';

/// Repository contract for shorts operations
/// Defines interface for data layer access
abstract class CustomerShortsRepository {
  /// Fetches paginated list of shorts
  Future<List<CustomerShortEntity>> getShorts({int limit = 10, int offset = 0});

  /// Retrieves specific short by ID
  Future<CustomerShortEntity> getShortById(String id);

  /// Toggles like status for a short
  Future<bool> likeShort(String id);

  /// Increments view count for analytics
  Future<bool> incrementViewCount(String id);

  /// Retrieves shorts that have been downloaded locally
  Future<List<CustomerShortEntity>> getDownloadedShorts();
}