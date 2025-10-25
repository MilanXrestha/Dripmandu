import '../../../../../generated/protos/review.pb.dart';
import '../../domain/entities/review_entity.dart';

class ReviewModel extends ReviewEntity {
  final Review? protoReview;

  const ReviewModel({
    required super.id,
    required super.userId,
    required super.productId,
    required super.rating,
    super.commentEn = '',
    super.commentNp = '',
    super.createdAt = '',
    super.updatedAt = '',
    super.userName = '',
    this.protoReview,
  });

  factory ReviewModel.fromProto(Review pb) {
    // FIX: Handle all comment field variations
    String englishComment = pb.commentEn;
    if (englishComment.isEmpty && pb.hasComment()) {
      englishComment = pb.comment;
    }

    return ReviewModel(
      id: pb.id,
      userId: pb.userId,
      productId: pb.productId,
      rating: pb.rating,
      commentEn: englishComment,
      commentNp: pb.commentNp,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      userName: pb.userName,
      protoReview: pb,
    );
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      rating: json['rating'] ?? 0,
      // FIX: Better fallback chain for comments
      commentEn: json['comment_en']?.toString() ??
          json['comment']?.toString() ?? '',
      commentNp: json['comment_np']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      userName: json['user_name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'product_id': productId,
      'rating': rating,
      'comment_en': commentEn,
      'comment_np': commentNp,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'user_name': userName,
    };
  }

  Review toProto() {
    if (protoReview != null) return protoReview!;

    final pb = Review();
    pb.id = id;
    pb.userId = userId;
    pb.productId = productId;
    pb.rating = rating;
    pb.commentEn = commentEn;
    pb.commentNp = commentNp;
    pb.comment = commentEn.isNotEmpty ? commentEn : commentNp; // Default to English, fallback to Nepali
    pb.createdAt = createdAt;
    pb.updatedAt = updatedAt;
    pb.userName = userName;

    return pb;
  }
}

class ReviewStatisticsModel extends ReviewStatisticsEntity {
  final ReviewStatistics? protoReviewStatistics;

  const ReviewStatisticsModel({
    super.average = 0.0,
    super.count = 0,
    super.distribution = const {},
    this.protoReviewStatistics,
  });

  factory ReviewStatisticsModel.fromProto(ReviewStatistics pb) {
    final Map<String, int> distribution = {};
    pb.distribution.forEach((key, value) {
      distribution[key] = value;
    });

    return ReviewStatisticsModel(
      average: pb.average,
      count: pb.count,
      distribution: distribution,
      protoReviewStatistics: pb,
    );
  }

  factory ReviewStatisticsModel.fromJson(Map<String, dynamic> json) {
    final Map<String, int> distribution = {};
    if (json['distribution'] != null && json['distribution'] is Map) {
      (json['distribution'] as Map<String, dynamic>).forEach((key, value) {
        distribution[key] = value as int;
      });
    }

    return ReviewStatisticsModel(
      average: (json['average'] ?? 0.0).toDouble(),
      count: json['count'] ?? 0,
      distribution: distribution,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'average': average,
      'count': count,
      'distribution': distribution,
    };
  }

  ReviewStatistics toProto() {
    if (protoReviewStatistics != null) return protoReviewStatistics!;

    final pb = ReviewStatistics();
    pb.average = average;
    pb.count = count;

    distribution.forEach((key, value) {
      pb.distribution[key] = value;
    });

    return pb;
  }
}

class ProductReviewsModel extends ProductReviewsEntity {
  final ProductReviewsResponse? protoProductReviews;

  const ProductReviewsModel({
    required super.reviews,
    required super.stats,
    this.protoProductReviews,
  });

  factory ProductReviewsModel.fromProto(ProductReviewsResponse pb) {
    final reviews = pb.reviews.map((review) => ReviewModel.fromProto(review)).toList();
    final stats = ReviewStatisticsModel.fromProto(pb.stats);

    return ProductReviewsModel(
      reviews: reviews,
      stats: stats,
      protoProductReviews: pb,
    );
  }

  factory ProductReviewsModel.fromJson(Map<String, dynamic> json) {
    List<ReviewModel> reviews = [];
    if (json['reviews'] != null && json['reviews'] is List) {
      reviews = (json['reviews'] as List)
          .map((review) => ReviewModel.fromJson(review))
          .toList();
    }

    return ProductReviewsModel(
      reviews: reviews,
      stats: json['stats'] != null
          ? ReviewStatisticsModel.fromJson(json['stats'])
          : const ReviewStatisticsModel(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reviews': reviews.map((review) => (review as ReviewModel).toJson()).toList(),
      'stats': (stats as ReviewStatisticsModel).toJson(),
    };
  }

  ProductReviewsResponse toProto() {
    if (protoProductReviews != null) return protoProductReviews!;

    final pb = ProductReviewsResponse();

    for (var review in reviews) {
      pb.reviews.add((review as ReviewModel).toProto());
    }

    pb.stats = (stats as ReviewStatisticsModel).toProto();

    return pb;
  }
}