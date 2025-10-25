import '../../../../../../../generated/protos/short.pb.dart';
import '../../domain/entities/shorts_entity.dart';

class ShortModel extends ShortEntity {
  final Short? protoShort;

  const ShortModel({
    required super.id,
    required super.titleEn,
    required super.titleNp,
    super.descriptionEn,
    super.descriptionNp,
    required super.videoUrl,
    required super.thumbnailUrl,
    super.viewCount,
    super.likeCount,
    super.productId,
    super.productName,
    super.price,
    super.discountPrice,
    super.productImage,
    super.userLiked,
    super.createdAt,
    super.updatedAt,
    this.protoShort,
  });

  factory ShortModel.fromProto(Short pb) {
    return ShortModel(
      id: pb.id,
      titleEn: pb.titleEn,
      titleNp: pb.titleNp,
      descriptionEn: pb.descriptionEn,
      descriptionNp: pb.descriptionNp,
      videoUrl: pb.videoUrl,
      thumbnailUrl: pb.thumbnailUrl,
      viewCount: pb.viewCount,
      likeCount: pb.likeCount,
      productId: pb.productId,
      productName: pb.productName,
      price: pb.price,
      discountPrice: pb.discountPrice > 0 ? pb.discountPrice : null,
      productImage: pb.productImage,
      userLiked: pb.userLiked,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      protoShort: pb,
    );
  }

  factory ShortModel.fromJson(Map<String, dynamic> json) {
    // Create protobuf object
    final pb = Short();
    pb.id = json['id']?.toString() ?? '';
    pb.titleEn = json['title_en'] ?? json['title'] ?? '';
    pb.titleNp = json['title_np'] ?? '';
    pb.title = json['title'] ?? '';
    pb.descriptionEn = json['description_en'] ?? json['description'] ?? '';
    pb.descriptionNp = json['description_np'] ?? '';
    pb.description = json['description'] ?? '';
    pb.videoUrl = json['video_url'] ?? '';
    pb.thumbnailUrl = json['thumbnail_url'] ?? '';
    pb.viewCount = json['view_count'] ?? 0;
    pb.likeCount = json['like_count'] ?? 0;
    pb.productId = json['product_id']?.toString() ?? '';
    pb.productName = json['product_name'] ?? '';
    pb.price = (json['price'] ?? 0).toDouble();
    pb.discountPrice = json['discount_price'] != null ? (json['discount_price']).toDouble() : 0;
    pb.productImage = json['product_image'] ?? '';
    pb.userLiked = json['user_liked'] ?? false;
    pb.createdAt = json['created_at'] ?? '';
    pb.updatedAt = json['updated_at'] ?? '';

    return ShortModel(
      id: pb.id,
      titleEn: pb.titleEn,
      titleNp: pb.titleNp,
      descriptionEn: pb.descriptionEn,
      descriptionNp: pb.descriptionNp,
      videoUrl: pb.videoUrl,
      thumbnailUrl: pb.thumbnailUrl,
      viewCount: pb.viewCount,
      likeCount: pb.likeCount,
      productId: pb.productId,
      productName: pb.productName,
      price: pb.price,
      discountPrice: pb.discountPrice > 0 ? pb.discountPrice : null,
      productImage: pb.productImage,
      userLiked: pb.userLiked,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      protoShort: pb,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title_en': titleEn,
      'title_np': titleNp,
      'description_en': descriptionEn,
      'description_np': descriptionNp,
      'video_url': videoUrl,
      'thumbnail_url': thumbnailUrl,
      'product_id': productId,
    };
  }

  Short toProto() {
    if (protoShort != null) return protoShort!;

    final pb = Short();
    pb.id = id;
    pb.titleEn = titleEn;
    pb.titleNp = titleNp;
    pb.title = titleEn; // Use English title as default title
    pb.descriptionEn = descriptionEn;
    pb.descriptionNp = descriptionNp;
    pb.description = descriptionEn; // Use English description as default description
    pb.videoUrl = videoUrl;
    pb.thumbnailUrl = thumbnailUrl;
    pb.viewCount = viewCount;
    pb.likeCount = likeCount;
    pb.productId = productId;
    pb.productName = productName;
    pb.price = price;
    pb.discountPrice = discountPrice ?? 0;
    pb.productImage = productImage;
    pb.userLiked = userLiked;
    pb.createdAt = createdAt;
    pb.updatedAt = updatedAt;

    return pb;
  }

  factory ShortModel.fromEntity(ShortEntity entity) {
    // Create protobuf object
    final pb = Short();
    pb.id = entity.id;
    pb.titleEn = entity.titleEn;
    pb.titleNp = entity.titleNp;
    pb.title = entity.titleEn;
    pb.descriptionEn = entity.descriptionEn;
    pb.descriptionNp = entity.descriptionNp;
    pb.description = entity.descriptionEn;
    pb.videoUrl = entity.videoUrl;
    pb.thumbnailUrl = entity.thumbnailUrl;
    pb.viewCount = entity.viewCount;
    pb.likeCount = entity.likeCount;
    pb.productId = entity.productId;
    pb.productName = entity.productName;
    pb.price = entity.price;
    pb.discountPrice = entity.discountPrice ?? 0;
    pb.productImage = entity.productImage;
    pb.userLiked = entity.userLiked;
    pb.createdAt = entity.createdAt;
    pb.updatedAt = entity.updatedAt;

    return ShortModel(
      id: entity.id,
      titleEn: entity.titleEn,
      titleNp: entity.titleNp,
      descriptionEn: entity.descriptionEn,
      descriptionNp: entity.descriptionNp,
      videoUrl: entity.videoUrl,
      thumbnailUrl: entity.thumbnailUrl,
      viewCount: entity.viewCount,
      likeCount: entity.likeCount,
      productId: entity.productId,
      productName: entity.productName,
      price: entity.price,
      discountPrice: entity.discountPrice,
      productImage: entity.productImage,
      userLiked: entity.userLiked,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      protoShort: pb,
    );
  }
}