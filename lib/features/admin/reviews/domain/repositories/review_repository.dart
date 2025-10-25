import '../entities/review_entity.dart';

abstract class ReviewRepository {
  Future<List<ReviewEntity>> getAllReviews();
  Future<ProductReviewsEntity> getProductReviews(String productId);
  Future<ReviewEntity> getReviewById(String id);
  Future<bool> deleteReview(String id);
  Future<ReviewStatisticsEntity> getReviewStatistics();

  // NEW METHOD
  Future<ReviewEntity> createReview({
    required String productId,
    required int rating,
    required String commentEn,
    String? commentNp,
  });
}