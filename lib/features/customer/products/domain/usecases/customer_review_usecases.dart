import 'package:firebase_auth/firebase_auth.dart';
import '../../../../admin/reviews/domain/entities/review_entity.dart';
import '../../../../admin/reviews/domain/repositories/review_repository.dart';
import '../../../order/data/repositories/customer_order_repository.dart';

class CustomerReviewUseCases {
  final ReviewRepository reviewRepository;
  final CustomerOrderRepository orderRepository;

  CustomerReviewUseCases({
    required this.reviewRepository,
    required this.orderRepository,
  });

  /// Get all reviews for a product
  Future<ProductReviewsEntity> getProductReviews(String productId) async {
    return await reviewRepository.getProductReviews(productId);
  }

  /// Check if user can review a product (has purchased it)
  Future<bool> canUserReviewProduct(String userId, String productId) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return false;
      }

      // Get user's orders
      final orders = await orderRepository.getUserOrders();

      // Filter to only delivered/completed orders
      final completedOrders = orders
          .where(
            (order) =>
                order.orderStatus.toLowerCase() == 'delivered' ||
                order.orderStatus.toLowerCase() == 'completed',
          )
          .toList();

      // Check if any order contains this product
      bool hasPurchased = false;
      for (var order in completedOrders) {
        final hasProduct = order.items.any(
          (item) => item.productId == productId,
        );
        if (hasProduct) {
          hasPurchased = true;

          break;
        }
      }

      if (!hasPurchased) {
        return false;
      }

      // Check if user already reviewed this product
      final reviews = await reviewRepository.getProductReviews(productId);
      final hasReviewed = reviews.reviews.any(
        (review) => review.userId == userId,
      );

      if (hasReviewed) {
        return false;
      }

      return true;
    } catch (e) {
      //  FIX: If there's an error (like 401), don't crash - just return false
      return false;
    }
  }

  /// Submit a review
  Future<ReviewEntity> submitReview({
    required String userId,
    required String productId,
    required int rating,
    required String commentEn,
    String? commentNp,
  }) async {
    try {
      //  Check if user can review (optional - backend should also validate)
      final canReview = await canUserReviewProduct(userId, productId);

      if (!canReview) {
        throw Exception('You can only review products you have purchased');
      }

      // Create review via repository
      return await reviewRepository.createReview(
        productId: productId,
        rating: rating,
        commentEn: commentEn,
        commentNp: commentNp,
      );
    } catch (e) {
      rethrow;
    }
  }
}
