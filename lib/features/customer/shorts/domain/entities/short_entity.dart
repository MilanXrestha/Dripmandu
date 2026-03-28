import 'package:equatable/equatable.dart';

/// Domain entity representing a customer-facing short video
/// Immutable data class with product linking and download tracking
class CustomerShortEntity extends Equatable {
  /// Unique identifier
  final String id;

  /// Short title
  final String title;

  /// Short description
  final String description;

  /// Remote video URL
  final String videoUrl;

  /// Thumbnail image URL
  final String thumbnailUrl;

  /// Total view count
  final int viewCount;

  /// Total like count
  final int likeCount;

  /// Whether current user has liked
  final bool isLiked;

  /// Linked product identifier
  final String? productId;

  /// Linked product name
  final String? productName;

  /// Linked product original price
  final double? price;

  /// Linked product discounted price
  final double? discountPrice;

  /// Linked product image URL
  final String? productImage;

  /// ISO timestamp when created
  final String createdAt;

  /// ISO timestamp when last updated
  final String updatedAt;



  const CustomerShortEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.thumbnailUrl,
    this.viewCount = 0,
    this.likeCount = 0,
    this.isLiked = false,
    this.productId,
    this.productName,
    this.price,
    this.discountPrice,
    this.productImage,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates copy with updated fields
  CustomerShortEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? videoUrl,
    String? thumbnailUrl,
    int? viewCount,
    int? likeCount,
    bool? isLiked,
    String? productId,
    String? productName,
    double? price,
    double? discountPrice,
    String? productImage,
    String? createdAt,
    String? updatedAt,
  }) {
    return CustomerShortEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      viewCount: viewCount ?? this.viewCount,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      productImage: productImage ?? this.productImage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    videoUrl,
    thumbnailUrl,
    viewCount,
    likeCount,
    isLiked,
    productId,
    productName,
    price,
    discountPrice,
    productImage,
    createdAt,
    updatedAt,
  ];
}