import '../entities/short_entity.dart';
import '../repositories/customer_shorts_repository.dart';

/// Use case for fetching paginated shorts
/// Encapsulates shorts retrieval logic
class GetShortsUseCase {
  final CustomerShortsRepository repository;

  GetShortsUseCase(this.repository);

  /// Executes shorts fetch operation
  /// Supports pagination with limit and offset
  Future<List<CustomerShortEntity>> call({
    int limit = 10,
    int offset = 0,
  }) async {
    return await repository.getShorts(limit: limit, offset: offset);
  }
}