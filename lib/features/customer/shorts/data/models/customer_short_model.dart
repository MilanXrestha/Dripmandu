import 'package:quick_cart/generated/protos/short.pb.dart';
import '../../domain/entities/short_entity.dart';

/// Data model for customer-facing short videos
/// Extends entity with serialization capabilities for protobuf and JSON
class CustomerShortModel extends CustomerShortEntity {
  const CustomerShortModel({
    required super.id,
    required super.title,
    required super.description,
    required super.videoUrl,
    required super.thumbnailUrl,
    super.viewCount,
    super.likeCount,
    super.isLiked,
    super.productId,
    super.productName,
    super.price,
    super.discountPrice,
    super.productImage,
    required super.createdAt,
    required super.updatedAt,
    super.isDownloaded,
    super.localVideoPath,
    super.localThumbnailPath,
  });

  /// Creates model from Protocol Buffer message
  /// Optimized for efficient data transfer from server
  factory CustomerShortModel.fromProto(Short proto, {String? localPath}) {
    return CustomerShortModel(
      id: proto.id,
      title: proto.titleEn,
      description: proto.descriptionEn,
      videoUrl: proto.videoUrl,
      thumbnailUrl: proto.thumbnailUrl,
      viewCount: proto.viewCount,
      likeCount: proto.likeCount,
      isLiked: proto.userLiked,
      productId: proto.productId.isNotEmpty ? proto.productId : null,
      productName: proto.productName.isNotEmpty ? proto.productName : null,
      price: proto.price > 0 ? proto.price : null,
      discountPrice: proto.discountPrice > 0 ? proto.discountPrice : null,
      productImage: proto.productImage.isNotEmpty ? proto.productImage : null,
      createdAt: proto.createdAt,
      updatedAt: proto.updatedAt,
      isDownloaded: localPath != null,
      localVideoPath: localPath,
    );
  }

  /// Creates model from JSON map
  /// Used for fallback parsing and local storage
  factory CustomerShortModel.fromJson(Map<String, dynamic> json) {
    return CustomerShortModel(
      id: json['id']?.toString() ?? '',
      title: json['title_en'] ?? json['title'] ?? '',
      description: json['description_en'] ?? json['description'] ?? '',
      videoUrl: json['video_url'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
      viewCount: json['view_count'] ?? 0,
      likeCount: json['like_count'] ?? 0,
      isLiked: json['user_liked'] ?? false,
      productId: json['product_id']?.toString(),
      productName: json['product_name'],
      price: json['price']?.toDouble(),
      discountPrice: json['discount_price']?.toDouble(),
      productImage: json['product_image'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      isDownloaded: json['is_downloaded'] ?? false,
      localVideoPath: json['local_video_path'],
      localThumbnailPath: json['local_thumbnail_path'],
    );
  }

  /// Converts model to JSON map for persistence
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title_en': title,
      'description_en': description,
      'video_url': videoUrl,
      'thumbnail_url': thumbnailUrl,
      'view_count': viewCount,
      'like_count': likeCount,
      'user_liked': isLiked,
      'product_id': productId,
      'product_name': productName,
      'price': price,
      'discount_price': discountPrice,
      'product_image': productImage,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_downloaded': isDownloaded,
      'local_video_path': localVideoPath,
      'local_thumbnail_path': localThumbnailPath,
    };
  }
}
