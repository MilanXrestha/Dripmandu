import '../../../../../../../generated/protos/product.pb.dart';
import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  final Product? protoProduct;

  const ProductModel({
    required super.id,
    required super.nameEn,
    required super.nameNp,
    super.descriptionEn,
    super.descriptionNp,
    required super.price,
    super.discountPrice,
    required super.categoryId,
    super.stockQuantity,
    super.isFeatured,
    super.isNewArrival,
    super.isBestDeal,
    super.isTopRated,
    super.categoryNameEn,
    super.categoryNameNp,
    super.images = const [],
    super.variants = const [],
    super.createdAt,
    super.updatedAt,
    super.averageRating,
    super.reviewCount,
    this.protoProduct,
  });

  /// From Proto
  factory ProductModel.fromProto(Product pb) {
    List<ProductImageEntity> images = [];
    for (var imgProto in pb.images) {
      images.add(ProductImageEntity(
        id: imgProto.id,
        productId: imgProto.productId,
        imageUrl: imgProto.imageUrl,
        isPrimary: imgProto.isPrimary,
      ));
    }

    List<ProductVariantEntity> variants = [];
    for (var variantProto in pb.variants) {
      variants.add(ProductVariantEntity(
        id: variantProto.id,
        productId: variantProto.productId,
        size: variantProto.size,
        color: variantProto.color,
        priceAdjustment: variantProto.priceAdjustment,
        stockQuantity: variantProto.stockQuantity,
      ));
    }

    return ProductModel(
      id: pb.id,
      nameEn: pb.nameEn,
      nameNp: pb.nameNp,
      descriptionEn: pb.descriptionEn,
      descriptionNp: pb.descriptionNp,
      price: pb.price,
      discountPrice: pb.discountPrice > 0 ? pb.discountPrice : null,
      categoryId: pb.categoryId,
      stockQuantity: pb.stockQuantity,
      isFeatured: pb.isFeatured,
      isNewArrival: pb.isNewArrival,
      isBestDeal: pb.isBestDeal,
      isTopRated: pb.isTopRated,
      categoryNameEn: pb.categoryNameEn,
      categoryNameNp: pb.categoryNameNp,
      images: images,
      variants: variants,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      averageRating: pb.averageRating,
      reviewCount: pb.reviewCount,
      protoProduct: pb,
    );
  }

  /// From JSON (API Response)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    

    // Extract ID
    final id = json['id']?.toString() ?? '';

    // Handle both API formats - list API uses 'name' while detail API uses 'name_en'/'name_np'
    final nameEn = json['name_en'] ?? json['name'] ?? '';
    final nameNp = json['name_np'] ?? '';

    // Same with descriptions
    final descriptionEn = json['description_en'] ?? json['description'] ?? '';
    final descriptionNp = json['description_np'] ?? '';

    final price = _toDouble(json['price']) ?? 0.0;
    final discountPrice = _toDouble(json['discount_price'] ?? json['discountPrice']);
    final categoryId = json['category_id']?.toString() ?? '';
    final stockQuantity = _parseInt(json['stock_quantity'] ?? json['stockQuantity']) ?? 0;

    // Category names - handle both formats
    final categoryNameEn = json['category_name_en'] ?? json['category_name'] ?? '';
    final categoryNameNp = json['category_name_np'] ?? '';

    final isFeatured = _toBool(json['is_featured']);
    final isNewArrival = _toBool(json['is_new_arrival']);
    final isBestDeal = _toBool(json['is_best_deal']);
    final isTopRated = _toBool(json['is_top_rated']);

    final createdAt = json['created_at'] ?? '';
    final updatedAt = json['updated_at'] ?? '';

    // PARSE REVIEW DATA - handle multiple formats
    final averageRating = _toDouble(
        json['average_rating'] ?? json['averageRating'] ?? json['avg_rating'] ?? 0.0
    ) ?? 0.0;
    final reviewCount = _parseInt(
        json['review_count'] ?? json['reviewCount'] ?? json['reviews_count'] ?? 0
    ) ?? 0;

    

    // Parse images - handle both formats
    List<ProductImageEntity> images = [];

    // Format 1: Detail view with images array
    if (json['images'] is List) {
      for (var img in json['images']) {
        if (img is Map<String, dynamic>) {
          images.add(ProductImageEntity(
            id: img['id']?.toString() ?? '',
            productId: img['product_id']?.toString() ?? '',
            imageUrl: img['image_url'] ?? '',
            isPrimary: _toBool(img['is_primary']),
          ));
        }
      }
    }

    // Format 2: List view with primary_image
    else if (json['primary_image'] != null && json['primary_image'].toString().isNotEmpty) {
      images.add(ProductImageEntity(
        id: '1',
        productId: id,
        imageUrl: json['primary_image'],
        isPrimary: true,
      ));
    }

    // Parse variants - only available in detail view
    List<ProductVariantEntity> variants = [];
    if (json['variants'] is List) {
      for (var variant in json['variants']) {
        if (variant is Map<String, dynamic>) {
          variants.add(ProductVariantEntity(
            id: variant['id']?.toString() ?? '',
            productId: variant['product_id']?.toString() ?? '',
            size: variant['size'],
            color: variant['color'],
            priceAdjustment: _toDouble(variant['price_adjustment']) ?? 0.0,
            stockQuantity: variant['stock_quantity'] ?? 0,
          ));
        }
      }
    }

    // Create proto model
    final pb = Product();
    pb.id = id;
    pb.nameEn = nameEn;
    pb.nameNp = nameNp;
    pb.descriptionEn = descriptionEn;
    pb.descriptionNp = descriptionNp;
    pb.price = price;
    pb.discountPrice = discountPrice ?? 0.0;
    pb.categoryId = categoryId;
    pb.stockQuantity = stockQuantity;
    pb.isFeatured = isFeatured;
    pb.isNewArrival = isNewArrival;
    pb.isBestDeal = isBestDeal;
    pb.isTopRated = isTopRated;
    pb.categoryNameEn = categoryNameEn;
    pb.categoryNameNp = categoryNameNp;
    pb.createdAt = createdAt;
    pb.updatedAt = updatedAt;
    pb.averageRating = averageRating;  // Add this
    pb.reviewCount = reviewCount;      // Add this

    // Add images to proto
    for (var img in images) {
      final pbImg = ProductImage();
      pbImg.id = img.id;
      pbImg.productId = img.productId;
      pbImg.imageUrl = img.imageUrl;
      pbImg.isPrimary = img.isPrimary;
      pb.images.add(pbImg);
    }

    // Add variants to proto
    for (var variant in variants) {
      final pbVariant = ProductVariant();
      pbVariant.id = variant.id;
      pbVariant.productId = variant.productId;
      pbVariant.size = variant.size ?? '';
      pbVariant.color = variant.color ?? '';
      pbVariant.priceAdjustment = variant.priceAdjustment;
      pbVariant.stockQuantity = variant.stockQuantity;
      pb.variants.add(pbVariant);
    }

    return ProductModel(
      id: id,
      nameEn: nameEn,
      nameNp: nameNp,
      descriptionEn: descriptionEn,
      descriptionNp: descriptionNp,
      price: price,
      discountPrice: discountPrice,
      categoryId: categoryId,
      stockQuantity: stockQuantity,
      isFeatured: isFeatured,
      isNewArrival: isNewArrival,
      isBestDeal: isBestDeal,
      isTopRated: isTopRated,
      categoryNameEn: categoryNameEn,
      categoryNameNp: categoryNameNp,
      images: images,
      variants: variants,
      createdAt: createdAt,
      updatedAt: updatedAt,
      averageRating: averageRating,  // Add this
      reviewCount: reviewCount,      // Add this
      protoProduct: pb,
    );
  }

  /// To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_en': nameEn,
      'name_np': nameNp,
      'description_en': descriptionEn,
      'description_np': descriptionNp,
      'price': price,
      'discount_price': discountPrice,
      'category_id': categoryId,
      'stock_quantity': stockQuantity,
      'is_featured': isFeatured,
      'is_new_arrival': isNewArrival,
      'is_best_deal': isBestDeal,
      'is_top_rated': isTopRated,
      'category_name_en': categoryNameEn,
      'category_name_np': categoryNameNp,
      'average_rating': averageRating,  // Add this
      'review_count': reviewCount,      // Add this
      'images': images
          .map((i) => {
        'id': i.id,
        'product_id': i.productId,
        'image_url': i.imageUrl,
        'is_primary': i.isPrimary,
      })
          .toList(),
      'variants': variants
          .map((v) => {
        'id': v.id,
        'product_id': v.productId,
        'size': v.size,
        'color': v.color,
        'price_adjustment': v.priceAdjustment,
        'stock_quantity': v.stockQuantity,
      })
          .toList(),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// For API requests (snake_case format)
  Map<String, dynamic> toApiJson() {
    return {
      'name_en': nameEn,
      'name_np': nameNp,
      'description_en': descriptionEn,
      'description_np': descriptionNp,
      'price': price,
      'discount_price': discountPrice,
      'category_id': categoryId,
      'stock_quantity': stockQuantity,
      'is_featured': isFeatured,
      'is_new_arrival': isNewArrival,
      'is_best_deal': isBestDeal,
      'is_top_rated': isTopRated,
      'images': images
          .map((i) => {
        'image_url': i.imageUrl,
        'is_primary': i.isPrimary,
      })
          .toList(),
      'variants': variants
          .map((v) => {
        'size': v.size,
        'color': v.color,
        'price_adjustment': v.priceAdjustment,
        'stock_quantity': v.stockQuantity,
      })
          .toList(),
    };
  }

  /// To Proto
  Product toProto() {
    if (protoProduct != null) return protoProduct!;

    final pb = Product();
    pb.id = id;
    pb.nameEn = nameEn;
    pb.nameNp = nameNp;
    pb.descriptionEn = descriptionEn;
    pb.descriptionNp = descriptionNp;
    pb.price = price;
    pb.discountPrice = discountPrice ?? 0.0;
    pb.categoryId = categoryId;
    pb.stockQuantity = stockQuantity;
    pb.isFeatured = isFeatured;
    pb.isNewArrival = isNewArrival;
    pb.isBestDeal = isBestDeal;
    pb.isTopRated = isTopRated;
    pb.categoryNameEn = categoryNameEn ?? '';
    pb.categoryNameNp = categoryNameNp ?? '';
    pb.createdAt = createdAt;
    pb.updatedAt = updatedAt;
    pb.averageRating = averageRating;  // Add this
    pb.reviewCount = reviewCount;      // Add this

    // Add images
    for (var img in images) {
      final pbImg = ProductImage();
      pbImg.id = img.id;
      pbImg.productId = img.productId;
      pbImg.imageUrl = img.imageUrl;
      pbImg.isPrimary = img.isPrimary;
      pb.images.add(pbImg);
    }

    // Add variants
    for (var variant in variants) {
      final pbVariant = ProductVariant();
      pbVariant.id = variant.id;
      pbVariant.productId = variant.productId;
      pbVariant.size = variant.size ?? '';
      pbVariant.color = variant.color ?? '';
      pbVariant.priceAdjustment = variant.priceAdjustment;
      pbVariant.stockQuantity = variant.stockQuantity;
      pb.variants.add(pbVariant);
    }

    return pb;
  }

  /// From Entity
  factory ProductModel.fromEntity(ProductEntity e) {
    return ProductModel(
      id: e.id,
      nameEn: e.nameEn,
      nameNp: e.nameNp,
      descriptionEn: e.descriptionEn,
      descriptionNp: e.descriptionNp,
      price: e.price,
      discountPrice: e.discountPrice,
      categoryId: e.categoryId,
      stockQuantity: e.stockQuantity,
      isFeatured: e.isFeatured,
      isNewArrival: e.isNewArrival,
      isBestDeal: e.isBestDeal,
      isTopRated: e.isTopRated,
      categoryNameEn: e.categoryNameEn,
      categoryNameNp: e.categoryNameNp,
      images: e.images,
      variants: e.variants,
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
      averageRating: e.averageRating,
      reviewCount: e.reviewCount,
    );
  }

  /// Empty Constructor
  factory ProductModel.empty() => const ProductModel(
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

  // ========================================
  // HELPER METHODS
  // ========================================

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  static bool _toBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is int) return v == 1;
    if (v is String) return v.toLowerCase() == 'true' || v == '1';
    return false;
  }
}