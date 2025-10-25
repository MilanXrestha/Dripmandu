import 'package:equatable/equatable.dart';

class ShortEntity extends Equatable {
  final String id;
  final String titleEn;
  final String titleNp;
  final String descriptionEn;
  final String descriptionNp;
  final String videoUrl;
  final String thumbnailUrl;
  final int viewCount;
  final int likeCount;
  final String productId;
  final String productName;
  final double price;
  final double? discountPrice;
  final String productImage;
  final bool userLiked;
  final String createdAt;
  final String updatedAt;

  const ShortEntity({
    required this.id,
    required this.titleEn,
    required this.titleNp,
    this.descriptionEn = '',
    this.descriptionNp = '',
    required this.videoUrl,
    required this.thumbnailUrl,
    this.viewCount = 0,
    this.likeCount = 0,
    this.productId = '',
    this.productName = '',
    this.price = 0.0,
    this.discountPrice,
    this.productImage = '',
    this.userLiked = false,
    this.createdAt = '',
    this.updatedAt = '',
  });

  // Factory constructor for creating an empty instance
  factory ShortEntity.empty() => const ShortEntity(
    id: '',
    titleEn: '',
    titleNp: '',
    videoUrl: '',
    thumbnailUrl: '',
  );

  // Method to create a copy with modified fields
  ShortEntity copyWith({
    String? id,
    String? titleEn,
    String? titleNp,
    String? descriptionEn,
    String? descriptionNp,
    String? videoUrl,
    String? thumbnailUrl,
    int? viewCount,
    int? likeCount,
    String? productId,
    String? productName,
    double? price,
    double? discountPrice,
    String? productImage,
    bool? userLiked,
    String? createdAt,
    String? updatedAt,
  }) {
    return ShortEntity(
      id: id ?? this.id,
      titleEn: titleEn ?? this.titleEn,
      titleNp: titleNp ?? this.titleNp,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionNp: descriptionNp ?? this.descriptionNp,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      viewCount: viewCount ?? this.viewCount,
      likeCount: likeCount ?? this.likeCount,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      productImage: productImage ?? this.productImage,
      userLiked: userLiked ?? this.userLiked,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id, titleEn, titleNp, descriptionEn, descriptionNp, videoUrl, thumbnailUrl,
    viewCount, likeCount, productId, productName, price, discountPrice,
    productImage, userLiked, createdAt, updatedAt
  ];
}