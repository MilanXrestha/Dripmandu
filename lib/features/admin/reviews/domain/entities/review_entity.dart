import 'package:equatable/equatable.dart';

class ReviewEntity extends Equatable {
  final String id;
  final String userId;
  final String productId;
  final int rating;
  final String commentEn;
  final String commentNp;
  final String createdAt;
  final String updatedAt;
  final String userName;

  const ReviewEntity({
    required this.id,
    required this.userId,
    required this.productId,
    required this.rating,
    this.commentEn = '',
    this.commentNp = '',
    this.createdAt = '',
    this.updatedAt = '',
    this.userName = '',
  });

  factory ReviewEntity.empty() => const ReviewEntity(
    id: '',
    userId: '',
    productId: '',
    rating: 0,
  );

  ReviewEntity copyWith({
    String? id,
    String? userId,
    String? productId,
    int? rating,
    String? commentEn,
    String? commentNp,
    String? createdAt,
    String? updatedAt,
    String? userName,
  }) {
    return ReviewEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      productId: productId ?? this.productId,
      rating: rating ?? this.rating,
      commentEn: commentEn ?? this.commentEn,
      commentNp: commentNp ?? this.commentNp,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userName: userName ?? this.userName,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    productId,
    rating,
    commentEn,
    commentNp,
    createdAt,
    updatedAt,
    userName,
  ];
}

class ReviewStatisticsEntity extends Equatable {
  final double average;
  final int count;
  final Map<String, int> distribution;

  const ReviewStatisticsEntity({
    this.average = 0.0,
    this.count = 0,
    this.distribution = const {},
  });

  factory ReviewStatisticsEntity.empty() => const ReviewStatisticsEntity();

  ReviewStatisticsEntity copyWith({
    double? average,
    int? count,
    Map<String, int>? distribution,
  }) {
    return ReviewStatisticsEntity(
      average: average ?? this.average,
      count: count ?? this.count,
      distribution: distribution ?? this.distribution,
    );
  }

  @override
  List<Object?> get props => [average, count, distribution];
}

class ProductReviewsEntity extends Equatable {
  final List<ReviewEntity> reviews;
  final ReviewStatisticsEntity stats;

  const ProductReviewsEntity({
    required this.reviews,
    required this.stats,
  });

  @override
  List<Object?> get props => [reviews, stats];
}