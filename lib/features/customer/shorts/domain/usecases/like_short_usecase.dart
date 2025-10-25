import '../repositories/customer_shorts_repository.dart';

/// Use case for toggling short like status
/// Encapsulates like interaction logic
class LikeShortUseCase {
  final CustomerShortsRepository repository;

  LikeShortUseCase(this.repository);

  /// Executes like toggle operation
  /// Returns success status
  Future<bool> call(String shortId) async {
    return await repository.likeShort(shortId);
  }
}
