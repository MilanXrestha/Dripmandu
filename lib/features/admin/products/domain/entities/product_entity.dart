import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String nameEn;
  final String nameNp;
  final String descriptionEn;
  final String descriptionNp;
  final double price;
  final double? discountPrice;
  final String categoryId;
  final int stockQuantity;
  final bool isFeatured;
  final bool isNewArrival;
  final bool isBestDeal;
  final bool isTopRated;
  final String? categoryNameEn;
  final String? categoryNameNp;
  final List<ProductImageEntity> images;
  final List<ProductVariantEntity> variants;
  final String createdAt;
  final String updatedAt;
  final double averageRating;
  final int reviewCount;

  const ProductEntity({
    required this.id,
    required this.nameEn,
    required this.nameNp,
    this.descriptionEn = '',
    this.descriptionNp = '',
    required this.price,
    this.discountPrice,
    required this.categoryId,
    this.stockQuantity = 0,
    this.isFeatured = false,
    this.isNewArrival = false,
    this.isBestDeal = false,
    this.isTopRated = false,
    this.categoryNameEn,
    this.categoryNameNp,
    this.images = const [],
    this.variants = const [],
    this.createdAt = '',
    this.updatedAt = '',
    this.averageRating = 0.0,
    this.reviewCount = 0,
  });

  /// Factory constructor for creating an empty instance
  factory ProductEntity.empty() => const ProductEntity(
    id: '',
    nameEn: '',
    nameNp: '',
    descriptionEn: '',
    descriptionNp: '',
    price: 0.0,
    categoryId: '',
    stockQuantity: 0,
    isFeatured: false,
    isNewArrival: false,
    isBestDeal: false,
    isTopRated: false,
    images: [],
    variants: [],
    averageRating: 0.0,
    reviewCount: 0,
  );

  /// Method to create a copy with modified fields
  ProductEntity copyWith({
    String? id,
    String? nameEn,
    String? nameNp,
    String? descriptionEn,
    String? descriptionNp,
    double? price,
    double? discountPrice,
    String? categoryId,
    int? stockQuantity,
    bool? isFeatured,
    bool? isNewArrival,
    bool? isBestDeal,
    bool? isTopRated,
    String? categoryNameEn,
    String? categoryNameNp,
    List<ProductImageEntity>? images,
    List<ProductVariantEntity>? variants,
    String? createdAt,
    String? updatedAt,
    double? averageRating,
    int? reviewCount,
  }) {
    return ProductEntity(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameNp: nameNp ?? this.nameNp,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionNp: descriptionNp ?? this.descriptionNp,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      categoryId: categoryId ?? this.categoryId,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      isFeatured: isFeatured ?? this.isFeatured,
      isNewArrival: isNewArrival ?? this.isNewArrival,
      isBestDeal: isBestDeal ?? this.isBestDeal,
      isTopRated: isTopRated ?? this.isTopRated,
      categoryNameEn: categoryNameEn ?? this.categoryNameEn,
      categoryNameNp: categoryNameNp ?? this.categoryNameNp,
      images: images ?? this.images,
      variants: variants ?? this.variants,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      averageRating: averageRating ?? this.averageRating,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    nameEn,
    nameNp,
    descriptionEn,
    descriptionNp,
    price,
    discountPrice,
    categoryId,
    stockQuantity,
    isFeatured,
    isNewArrival,
    isBestDeal,
    isTopRated,
    categoryNameEn,
    categoryNameNp,
    images,
    variants,
    createdAt,
    updatedAt,
    averageRating,
    reviewCount,
  ];
}

class ProductImageEntity extends Equatable {
  final String id;
  final String productId;
  final String imageUrl;
  final bool isPrimary;

  const ProductImageEntity({
    required this.id,
    required this.productId,
    required this.imageUrl,
    this.isPrimary = false,
  });

  /// Factory constructor for creating an empty instance
  factory ProductImageEntity.empty() => const ProductImageEntity(
    id: '',
    productId: '',
    imageUrl: '',
    isPrimary: false,
  );

  /// Method to create a copy with modified fields
  ProductImageEntity copyWith({
    String? id,
    String? productId,
    String? imageUrl,
    bool? isPrimary,
  }) {
    return ProductImageEntity(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      imageUrl: imageUrl ?? this.imageUrl,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  @override
  List<Object?> get props => [id, productId, imageUrl, isPrimary];
}

class ProductVariantEntity extends Equatable {
  final String id;
  final String productId;
  final String? size;
  final String? color;
  final double priceAdjustment;
  final int stockQuantity;

  const ProductVariantEntity({
    required this.id,
    required this.productId,
    this.size,
    this.color,
    this.priceAdjustment = 0,
    this.stockQuantity = 0,
  });

  /// Factory constructor for creating an empty instance
  factory ProductVariantEntity.empty() => const ProductVariantEntity(
    id: '',
    productId: '',
    size: null,
    color: null,
    priceAdjustment: 0,
    stockQuantity: 0,
  );

  /// Method to create a copy with modified fields
  ProductVariantEntity copyWith({
    String? id,
    String? productId,
    String? size,
    String? color,
    double? priceAdjustment,
    int? stockQuantity,
  }) {
    return ProductVariantEntity(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      size: size ?? this.size,
      color: color ?? this.color,
      priceAdjustment: priceAdjustment ?? this.priceAdjustment,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }

  @override
  List<Object?> get props => [id, productId, size, color, priceAdjustment, stockQuantity];
}