import '../entities/review_entity.dart';
import '../repositories/review_repository.dart';

class ReviewUseCases {
  final ReviewRepository repository;

  ReviewUseCases(this.repository);

  Future<List<ReviewEntity>> getAllReviews() async {
    return await repository.getAllReviews();
  }

  Future<ProductReviewsEntity> getProductReviews(String productId) async {
    return await repository.getProductReviews(productId);
  }

  Future<ReviewEntity> getReviewById(String id) async {
    return await repository.getReviewById(id);
  }

  Future<bool> deleteReview(String id) async {
    return await repository.deleteReview(id);
  }

  Future<ReviewStatisticsEntity> getReviewStatistics() async {
    return await repository.getReviewStatistics();
  }
}