import '../../../features/admin/banners/domain/entities/banner_entity.dart';
import '../../../features/admin/categories/domain/entities/category_entity.dart';
import '../../../features/admin/contents/domain/entities/content_entity.dart';
import '../../../features/admin/dashboard/domain/entities/dashboard_entity.dart';
import '../../../features/admin/orders/domain/entities/order_entity.dart';
import '../../../features/admin/products/domain/entities/product_entity.dart';
import '../../../features/admin/reports/domain/entities/report_entity.dart';
import '../../../features/admin/reviews/domain/entities/review_entity.dart';
import '../../../features/admin/shorts/domain/entities/shorts_entity.dart';
import '../../../features/admin/transactions/domain/entities/transaction_entity.dart';
import '../../../features/admin/users/domain/entities/user_entity.dart';
import '../../../features/admin/users/domain/entities/address_entity.dart';
import '../../../features/admin/cart/domain/entities/cart_entity.dart';
import '../../../features/admin/wishlist/domain/entities/wishlist_entity.dart';

/// Utility class for converting between entity objects and map representations
class EntityConverters {
  // ==================== CATEGORY CONVERTERS ====================
  static Map<String, dynamic> categoryToMap(CategoryEntity category) {
    return {
      'id': category.id,
      'name_en': category.nameEn,
      'name_np': category.nameNp,
      'description_en': category.descriptionEn,
      'description_np': category.descriptionNp,
      'image_url': category.imageUrl,
      'product_count': category.productCount,
      'created_at': category.createdAt,
      'updated_at': category.updatedAt,
    };
  }

  static CategoryEntity mapToCategory(Map<String, dynamic> map) {
    return CategoryEntity(
      id: map['id']?.toString() ?? '',
      nameEn: map['name_en'] ?? map['nameEn'] ?? '',
      nameNp: map['name_np'] ?? map['nameNp'] ?? '',
      descriptionEn: map['description_en'] ?? map['descriptionEn'] ?? '',
      descriptionNp: map['description_np'] ?? map['descriptionNp'] ?? '',
      imageUrl: map['image_url'] ?? map['imageUrl'] ?? '',
      productCount: map['product_count'] ?? map['productCount'] ?? 0,
      createdAt: map['created_at'] ?? map['createdAt'] ?? '',
      updatedAt: map['updated_at'] ?? map['updatedAt'] ?? '',
    );
  }

  // ==================== CART CONVERTERS ====================
  static Map<String, dynamic> cartToMap(CartEntity cart) {
    return {
      'id': cart.id,
      'userId': cart.userId,
      'items': cart.items.map((item) => cartItemToMap(item)).toList(),
      'total': cart.total,
      'itemCount': cart.itemCount,
    };
  }

  static CartEntity mapToCart(Map<String, dynamic> map) {
    final items = (map['items'] as List? ?? [])
        .where((item) => item is Map<String, dynamic>)
        .map((item) => mapToCartItem(item as Map<String, dynamic>))
        .toList();

    return CartEntity(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      items: items,
      total: _parseToDouble(map['total']) ?? 0.0,
      itemCount: map['itemCount'] ?? 0,
    );
  }

  // ==================== CART ITEM CONVERTERS ====================
  static Map<String, dynamic> cartItemToMap(CartItemEntity item) {
    return {
      'id': item.id,
      'productId': item.productId,
      'variantId': item.variantId,
      'quantity': item.quantity,
      'name': item.name,
      'price': item.price,
      'discountPrice': item.discountPrice,
      'imageUrl': item.imageUrl,
      'size': item.size,
      'color': item.color,
      'priceAdjustment': item.priceAdjustment,
      'unitPrice': item.unitPrice,
      'totalPrice': item.totalPrice,
    };
  }

  static CartItemEntity mapToCartItem(Map<String, dynamic> map) {
    return CartItemEntity(
      id: map['id'] ?? '',
      productId: map['productId'] ?? '',
      variantId: map['variantId'],
      quantity: map['quantity'] ?? 0,
      name: map['name'] ?? '',
      price: _parseToDouble(map['price']) ?? 0.0,
      discountPrice: _parseToDouble(map['discountPrice']),
      imageUrl: map['imageUrl'] ?? '',
      size: map['size'],
      color: map['color'],
      priceAdjustment: _parseToDouble(map['priceAdjustment']),
      unitPrice: _parseToDouble(map['unitPrice']) ?? 0.0,
      totalPrice: _parseToDouble(map['totalPrice']) ?? 0.0,
    );
  }

  // ==================== WISHLIST CONVERTERS ====================
  static Map<String, dynamic> wishlistToMap(WishlistEntity wishlist) {
    return {
      'id': wishlist.id,
      'userId': wishlist.userId,
      'items': wishlist.items.map((item) => wishlistItemToMap(item)).toList(),
      'itemCount': wishlist.itemCount,
    };
  }

  static WishlistEntity mapToWishlist(Map<String, dynamic> map) {
    final items = (map['items'] as List? ?? [])
        .where((item) => item is Map<String, dynamic>)
        .map((item) => mapToWishlistItem(item as Map<String, dynamic>))
        .toList();

    return WishlistEntity(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      items: items,
      itemCount: map['itemCount'] ?? 0,
    );
  }

  // ==================== WISHLIST ITEM CONVERTERS ====================
  static Map<String, dynamic> wishlistItemToMap(WishlistItemEntity item) {
    return {
      'id': item.id,
      'productId': item.productId,
      'name': item.name,
      'price': item.price,
      'discountPrice': item.discountPrice,
      'imageUrl': item.imageUrl,
    };
  }

  static WishlistItemEntity mapToWishlistItem(Map<String, dynamic> map) {
    return WishlistItemEntity(
      id: map['id'] ?? '',
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      price: _parseToDouble(map['price']) ?? 0.0,
      discountPrice: _parseToDouble(map['discountPrice']),
      imageUrl: map['imageUrl'] ?? '',
    );
  }

  // ==================== USER CONVERTERS ====================
  static Map<String, dynamic> userToMap(UserEntity user) {
    return {
      'id': user.id,
      'email': user.email,
      'fullName': user.fullName,
      'phone': user.phone,
      'isAdmin': user.isAdmin,
      'fcmToken': user.fcmToken,
      'userRole': user.userRole,
      'createdAt': user.createdAt,
      'updatedAt': user.updatedAt,
      'addresses': user.addresses.map((a) => addressToMap(a)).toList(),
    };
  }

  static UserEntity mapToUser(Map<String, dynamic> map) {
    final addresses = (map['addresses'] as List? ?? [])
        .where((a) => a is Map<String, dynamic>)
        .map((a) => mapToAddress(a as Map<String, dynamic>))
        .toList();

    return UserEntity(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      phone: map['phone'] ?? '',
      isAdmin: map['isAdmin'] ?? false,
      fcmToken: map['fcmToken'] ?? '',
      userRole: map['userRole'] ?? 'user',
      createdAt: map['createdAt'] ?? '',
      updatedAt: map['updatedAt'] ?? '',
      addresses: addresses,
    );
  }

  // ==================== ADDRESS CONVERTERS ====================
  static Map<String, dynamic> addressToMap(AddressEntity address) {
    return {
      'id': address.id,
      'userId': address.userId,
      'fullName': address.fullName,
      'phoneNumber': address.phoneNumber,
      'addressLine1': address.addressLine1,
      'addressLine2': address.addressLine2,
      'city': address.city,
      'state': address.state,
      'postalCode': address.postalCode,
      'country': address.country,
      'isDefault': address.isDefault,
    };
  }

  static AddressEntity mapToAddress(Map<String, dynamic> map) {
    return AddressEntity(
      id: map['id'] ?? '',
      userId: map['userId'] ?? map['user_id'] ?? '',
      fullName: map['fullName'] ?? map['full_name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? map['phone_number'] ?? '',
      addressLine1: map['addressLine1'] ?? map['address_line1'] ?? '',
      addressLine2: map['addressLine2'] ?? map['address_line2'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      postalCode: map['postalCode'] ?? map['postal_code'] ?? '',
      country: map['country'] ?? '',
      isDefault: map['isDefault'] ?? map['is_default'] ?? false,
    );
  }

  // ==================== BANNER CONVERTERS ====================
  static Map<String, dynamic> bannerToMap(BannerEntity banner) {
    return {
      'id': banner.id,
      'titleEn': banner.titleEn,
      'titleNp': banner.titleNp,
      'subtitleEn': banner.subtitleEn,
      'subtitleNp': banner.subtitleNp,
      'imageUrl': banner.imageUrl,
      'actionLink': banner.actionLink,
      'displayOrder': banner.displayOrder,
      'isActive': banner.isActive,
      'createdAt': banner.createdAt,
      'updatedAt': banner.updatedAt,
    };
  }

  static BannerEntity mapToBanner(Map<String, dynamic> map) {
    return BannerEntity(
      id: map['id'] ?? '',
      titleEn: map['titleEn'] ?? '',
      titleNp: map['titleNp'] ?? '',
      subtitleEn: map['subtitleEn'] ?? '',
      subtitleNp: map['subtitleNp'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      actionLink: map['actionLink'] ?? '',
      displayOrder: map['displayOrder'] ?? 0,
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] ?? '',
      updatedAt: map['updatedAt'] ?? '',
    );
  }

  // ==================== REPORT CONVERTERS ====================
  static Map<String, dynamic> reportToMap(ReportEntity report) {
    return {
      'category_analytics': report.categoryAnalytics
          .map((item) => categoryAnalyticsToMap(item))
          .toList(),
      'payment_method_analytics': report.paymentMethodAnalytics
          .map((item) => paymentMethodAnalyticsToMap(item))
          .toList(),
      'order_status_analytics': report.orderStatusAnalytics
          .map((item) => orderStatusAnalyticsToMap(item))
          .toList(),
      'monthly_revenue': report.monthlyRevenue
          .map((item) => monthlyRevenueDataToMap(item))
          .toList(),
      'daily_revenue': report.dailyRevenue
          .map((item) => dailyRevenueDataToMap(item))
          .toList(),
      'growth_rates': report.growthRates,
    };
  }

  static ReportEntity mapToReport(Map<String, dynamic> map) {
    final categoryAnalytics = (map['category_analytics'] as List? ?? [])
        .map((item) => mapToCategoryAnalytics(item as Map<String, dynamic>))
        .toList();

    final paymentMethodAnalytics =
    (map['payment_method_analytics'] as List? ?? [])
        .map(
          (item) =>
          mapToPaymentMethodAnalytics(item as Map<String, dynamic>),
    )
        .toList();

    final orderStatusAnalytics = (map['order_status_analytics'] as List? ?? [])
        .map((item) => mapToOrderStatusAnalytics(item as Map<String, dynamic>))
        .toList();

    final monthlyRevenue = (map['monthly_revenue'] as List? ?? [])
        .map((item) => mapToMonthlyRevenueData(item as Map<String, dynamic>))
        .toList();

    final dailyRevenue = (map['daily_revenue'] as List? ?? [])
        .map((item) => mapToDailyRevenueData(item as Map<String, dynamic>))
        .toList();

    final growthRates = <String, double>{};
    (map['growth_rates'] as Map? ?? {}).forEach((key, value) {
      if (key is String && value is num) {
        growthRates[key] = value.toDouble();
      }
    });

    return ReportEntity(
      categoryAnalytics: categoryAnalytics,
      paymentMethodAnalytics: paymentMethodAnalytics,
      orderStatusAnalytics: orderStatusAnalytics,
      monthlyRevenue: monthlyRevenue,
      dailyRevenue: dailyRevenue,
      growthRates: growthRates,
    );
  }

  static Map<String, dynamic> categoryAnalyticsToMap(
      CategoryAnalytics analytics,
      ) {
    return {
      'category': analytics.category,
      'sales_amount': analytics.salesAmount,
      'order_count': analytics.orderCount,
      'percentage': analytics.percentage,
    };
  }

  static CategoryAnalytics mapToCategoryAnalytics(Map<String, dynamic> map) {
    return CategoryAnalytics(
      category: map['category'] ?? '',
      salesAmount: _parseToDouble(map['sales_amount']) ?? 0.0,
      orderCount: map['order_count'] ?? 0,
      percentage: _parseToDouble(map['percentage']) ?? 0.0,
    );
  }

  static Map<String, dynamic> paymentMethodAnalyticsToMap(
      PaymentMethodAnalytics analytics,
      ) {
    return {
      'method': analytics.method,
      'amount': analytics.amount,
      'count': analytics.count,
      'percentage': analytics.percentage,
    };
  }

  static PaymentMethodAnalytics mapToPaymentMethodAnalytics(
      Map<String, dynamic> map,
      ) {
    return PaymentMethodAnalytics(
      method: map['method'] ?? '',
      amount: _parseToDouble(map['amount']) ?? 0.0,
      count: map['count'] ?? 0,
      percentage: _parseToDouble(map['percentage']) ?? 0.0,
    );
  }

  static Map<String, dynamic> orderStatusAnalyticsToMap(
      OrderStatusAnalytics analytics,
      ) {
    return {
      'status': analytics.status,
      'count': analytics.count,
      'percentage': analytics.percentage,
    };
  }

  static OrderStatusAnalytics mapToOrderStatusAnalytics(
      Map<String, dynamic> map,
      ) {
    return OrderStatusAnalytics(
      status: map['status'] ?? '',
      count: map['count'] ?? 0,
      percentage: _parseToDouble(map['percentage']) ?? 0.0,
    );
  }

  static Map<String, dynamic> monthlyRevenueDataToMap(MonthlyRevenueData data) {
    return {
      'month': data.month,
      'year': data.year,
      'revenue': data.revenue,
      'order_count': data.orderCount,
    };
  }

  static MonthlyRevenueData mapToMonthlyRevenueData(Map<String, dynamic> map) {
    return MonthlyRevenueData(
      month: map['month'] ?? '',
      year: map['year'] ?? 0,
      revenue: _parseToDouble(map['revenue']) ?? 0.0,
      orderCount: map['order_count'] ?? 0,
    );
  }

  static Map<String, dynamic> dailyRevenueDataToMap(DailyRevenueData data) {
    return {
      'date': data.date,
      'revenue': data.revenue,
      'order_count': data.orderCount,
    };
  }

  static DailyRevenueData mapToDailyRevenueData(Map<String, dynamic> map) {
    return DailyRevenueData(
      date: map['date'] ?? '',
      revenue: _parseToDouble(map['revenue']) ?? 0.0,
      orderCount: map['order_count'] ?? 0,
    );
  }

  // ==================== PRODUCT CONVERTERS ====================
  static Map<String, dynamic> productToMap(ProductEntity product) {
    return {
      'id': product.id,
      'name_en': product.nameEn,
      'name_np': product.nameNp,
      'description_en': product.descriptionEn,
      'description_np': product.descriptionNp,
      'price': product.price,
      'discount_price': product.discountPrice,
      'category_id': product.categoryId,
      'stock_quantity': product.stockQuantity,
      'is_featured': product.isFeatured,
      'is_new_arrival': product.isNewArrival,
      'is_best_deal': product.isBestDeal,
      'is_top_rated': product.isTopRated,
      'category_name_en': product.categoryNameEn,
      'category_name_np': product.categoryNameNp,
      'images': product.images.map((i) => productImageToMap(i)).toList(),
      'variants': product.variants.map((v) => productVariantToMap(v)).toList(),
      'created_at': product.createdAt,
      'updated_at': product.updatedAt,
      'average_rating': product.averageRating,
      'review_count': product.reviewCount,
    };
  }

  static ProductEntity mapToProduct(Map<String, dynamic> map) {
    final images = (map['images'] ?? map['product_images'] ?? [])
        .where((i) => i is Map<String, dynamic>)
        .map((i) => mapToProductImage(i as Map<String, dynamic>))
        .toList();

    final variants = (map['variants'] ?? map['product_variants'] ?? [])
        .where((v) => v is Map<String, dynamic>)
        .map((v) => mapToProductVariant(v as Map<String, dynamic>))
        .toList();

    return ProductEntity(
      id: (map['id'] ?? '').toString(),
      nameEn: map['name_en'] ?? map['nameEn'] ?? map['name'] ?? '',
      nameNp: map['name_np'] ?? map['nameNp'] ?? map['nepali_name'] ?? '',
      descriptionEn:
      map['description_en'] ??
          map['descriptionEn'] ??
          map['description'] ??
          '',
      descriptionNp:
      map['description_np'] ??
          map['descriptionNp'] ??
          map['nepali_description'] ??
          '',
      price: _parseToDouble(map['price']) ?? 0.0,
      discountPrice: _parseToDouble(
        map['discount_price'] ?? map['discountPrice'],
      ),
      categoryId: (map['category_id'] ?? map['categoryId'] ?? '').toString(),
      stockQuantity: map['stock_quantity'] ?? map['stockQuantity'] ?? 0,
      isFeatured: _parseToBool(map['is_featured'] ?? map['isFeatured']),
      isNewArrival: _parseToBool(map['is_new_arrival'] ?? map['isNewArrival']),
      isBestDeal: _parseToBool(map['is_best_deal'] ?? map['isBestDeal']),
      isTopRated: _parseToBool(map['is_top_rated'] ?? map['isTopRated']),
      categoryNameEn: map['category_name_en'] ?? map['categoryNameEn'] ?? '',
      categoryNameNp: map['category_name_np'] ?? map['categoryNameNp'] ?? '',
      images: images,
      variants: variants,
      createdAt: map['created_at'] ?? map['createdAt'] ?? '',
      updatedAt: map['updated_at'] ?? map['updatedAt'] ?? '',
      averageRating: _parseToDouble(map['average_rating'] ?? map['averageRating']) ?? 0.0,
      reviewCount: map['review_count'] ?? map['reviewCount'] ?? 0,
    );
  }

  static Map<String, dynamic> productImageToMap(ProductImageEntity image) {
    return {
      'id': image.id,
      'product_id': image.productId,
      'image_url': image.imageUrl,
      'is_primary': image.isPrimary,
    };
  }

  static ProductImageEntity mapToProductImage(Map<String, dynamic> map) {
    return ProductImageEntity(
      id: map['id']?.toString() ?? '',
      productId:
      map['product_id']?.toString() ?? map['productId']?.toString() ?? '',
      imageUrl: map['image_url'] ?? map['imageUrl'] ?? '',
      isPrimary: _parseToBool(map['is_primary'] ?? map['isPrimary']),
    );
  }

  static Map<String, dynamic> productVariantToMap(
      ProductVariantEntity variant,
      ) {
    return {
      'id': variant.id,
      'product_id': variant.productId,
      'size': variant.size,
      'color': variant.color,
      'price_adjustment': variant.priceAdjustment,
      'stock_quantity': variant.stockQuantity,
    };
  }

  static ProductVariantEntity mapToProductVariant(Map<String, dynamic> map) {
    return ProductVariantEntity(
      id: map['id']?.toString() ?? '',
      productId:
      map['product_id']?.toString() ?? map['productId']?.toString() ?? '',
      size: map['size'],
      color: map['color'],
      priceAdjustment:
      _parseToDouble(map['price_adjustment'] ?? map['priceAdjustment']) ??
          0.0,
      stockQuantity: map['stock_quantity'] ?? map['stockQuantity'] ?? 0,
    );
  }

  // ==================== ORDER CONVERTERS ====================
  // FIXED: Handles both snake_case and camelCase
  static Map<String, dynamic> orderToMap(OrderEntity order) {
    // Don't save empty orders
    if (order.id.isEmpty || order.userId.isEmpty) {
      
      return {};
    }

    return {
      'id': order.id,
      'user_id': order.userId,
      'total_amount': order.totalAmount,
      'payment_method': order.paymentMethod,
      'payment_status': order.paymentStatus,
      'order_status': order.orderStatus,
      'transaction_id': order.transactionId,
      'shipping_address_id': order.shippingAddressId,
      'created_at': order.createdAt,
      'updated_at': order.updatedAt,
      'items': order.items.map((item) => orderItemToMap(item)).toList(),
      'shipping_address': order.shippingAddress != null
          ? addressToMap(order.shippingAddress!)
          : null,
      'display_order_number': order.displayOrderNumber,
    };
  }

  // FIXED: Validates and handles both formats
  static OrderEntity mapToOrder(Map<String, dynamic> map) {
    try {
      // Extract ID (handle both formats)
      final id = (map['id'] ?? '').toString().trim();
      final userId = (map['user_id'] ?? map['userId'] ?? '').toString().trim();

      // Validate required fields
      if (id.isEmpty || userId.isEmpty) {
        
        
        return OrderEntity.empty();
      }

      // Parse items
      final items = <OrderItemEntity>[];
      if (map['items'] != null && map['items'] is List) {
        for (var item in map['items']) {
          if (item is Map<String, dynamic>) {
            try {
              final orderItem = mapToOrderItem(item);
              if (orderItem.id.isNotEmpty) {
                items.add(orderItem);
              }
            } catch (e) {
              
            }
          }
        }
      }

      // Parse shipping address
      AddressEntity? shippingAddress;
      if (map['shipping_address'] is Map) {
        try {
          shippingAddress = mapToAddress(
            map['shipping_address'] as Map<String, dynamic>,
          );
        } catch (e) {
          
        }
      } else if (map['shippingAddress'] is Map) {
        try {
          shippingAddress = mapToAddress(
            map['shippingAddress'] as Map<String, dynamic>,
          );
        } catch (e) {
          
        }
      }

      return OrderEntity(
        id: id,
        userId: userId,
        totalAmount: _parseToDouble(
          map['total_amount'] ?? map['totalAmount'],
        ) ?? 0.0,
        paymentMethod: (map['payment_method'] ?? map['paymentMethod'] ?? '').toString(),
        paymentStatus: (map['payment_status'] ?? map['paymentStatus'] ?? '').toString(),
        orderStatus: (map['order_status'] ?? map['orderStatus'] ?? '').toString(),
        transactionId: (map['transaction_id'] ?? map['transactionId'] ?? '').toString(),
        shippingAddressId: (map['shipping_address_id'] ?? map['shippingAddressId'] ?? '').toString(),
        createdAt: (map['created_at'] ?? map['createdAt'] ?? '').toString(),
        updatedAt: (map['updated_at'] ?? map['updatedAt'] ?? '').toString(),
        items: items,
        shippingAddress: shippingAddress,
        displayOrderNumber: (map['display_order_number'] ?? map['displayOrderNumber'])?.toString(),
      );
    } catch (e) {
      
      
      return OrderEntity.empty();
    }
  }

  // ==================== ORDER ITEM CONVERTERS ====================
  static Map<String, dynamic> orderItemToMap(OrderItemEntity item) {
    return {
      'id': item.id,
      'order_id': item.orderId,
      'product_id': item.productId,
      'variant_id': item.variantId,
      'product_name': item.productName,
      'unit_price': item.unitPrice,
      'quantity': item.quantity,
      'total_price': item.totalPrice,
      'image_url': item.imageUrl,
      'size': item.size,
      'color': item.color,
    };
  }

  static OrderItemEntity mapToOrderItem(Map<String, dynamic> map) {
    return OrderItemEntity(
      id: (map['id'] ?? '').toString(),
      orderId: (map['order_id'] ?? map['orderId'] ?? '').toString(),
      productId: (map['product_id'] ?? map['productId'] ?? '').toString(),
      variantId: (map['variant_id'] ?? map['variantId'] ?? '').toString(),
      productName: (map['product_name'] ?? map['productName'] ?? '').toString(),
      unitPrice: _parseToDouble(map['unit_price'] ?? map['unitPrice']) ?? 0.0,
      quantity: map['quantity'] ?? 0,
      totalPrice: _parseToDouble(map['total_price'] ?? map['totalPrice']) ?? 0.0,
      imageUrl: (map['image_url'] ?? map['imageUrl'] ?? '').toString(),
      size: (map['size'] ?? '').toString(),
      color: (map['color'] ?? '').toString(),
    );
  }

  // ==================== REVIEW CONVERTERS ====================
  static Map<String, dynamic> reviewToMap(ReviewEntity review) {
    return {
      'id': review.id,
      'userId': review.userId,
      'productId': review.productId,
      'rating': review.rating,
      'commentEn': review.commentEn,
      'commentNp': review.commentNp,
      'createdAt': review.createdAt,
      'updatedAt': review.updatedAt,
      'userName': review.userName,
    };
  }

  static ReviewEntity mapToReview(Map<String, dynamic> map) {
    return ReviewEntity(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      productId: map['productId'] ?? '',
      rating: map['rating'] ?? 0,
      commentEn: map['commentEn'] ?? '',
      commentNp: map['commentNp'] ?? '',
      createdAt: map['createdAt'] ?? '',
      updatedAt: map['updatedAt'] ?? '',
      userName: map['userName'] ?? '',
    );
  }

  static Map<String, dynamic> reviewStatisticsToMap(
      ReviewStatisticsEntity stats,
      ) {
    return {
      'average': stats.average,
      'count': stats.count,
      'distribution': stats.distribution,
    };
  }

  static ReviewStatisticsEntity mapToReviewStatistics(
      Map<String, dynamic> map,
      ) {
    final distribution = <String, int>{};
    (map['distribution'] as Map? ?? {}).forEach((key, value) {
      if (value is int) {
        distribution[key.toString()] = value;
      }
    });

    return ReviewStatisticsEntity(
      average: _parseToDouble(map['average']) ?? 0.0,
      count: map['count'] ?? 0,
      distribution: distribution,
    );
  }

  // ==================== SHORT CONVERTERS ====================
  static Map<String, dynamic> shortToMap(ShortEntity short) {
    return {
      'id': short.id,
      'titleEn': short.titleEn,
      'titleNp': short.titleNp,
      'descriptionEn': short.descriptionEn,
      'descriptionNp': short.descriptionNp,
      'videoUrl': short.videoUrl,
      'thumbnailUrl': short.thumbnailUrl,
      'viewCount': short.viewCount,
      'likeCount': short.likeCount,
      'productId': short.productId,
      'productName': short.productName,
      'price': short.price,
      'discountPrice': short.discountPrice,
      'productImage': short.productImage,
      'userLiked': short.userLiked,
      'createdAt': short.createdAt,
      'updatedAt': short.updatedAt,
    };
  }

  static ShortEntity mapToShort(Map<String, dynamic> map) {
    return ShortEntity(
      id: map['id'] ?? '',
      titleEn: map['titleEn'] ?? '',
      titleNp: map['titleNp'] ?? '',
      descriptionEn: map['descriptionEn'] ?? '',
      descriptionNp: map['descriptionNp'] ?? '',
      videoUrl: map['videoUrl'] ?? '',
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      viewCount: map['viewCount'] ?? 0,
      likeCount: map['likeCount'] ?? 0,
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      price: _parseToDouble(map['price']) ?? 0.0,
      discountPrice: _parseToDouble(map['discountPrice']),
      productImage: map['productImage'] ?? '',
      userLiked: map['userLiked'] ?? false,
      createdAt: map['createdAt'] ?? '',
      updatedAt: map['updatedAt'] ?? '',
    );
  }

  // ==================== TRANSACTION CONVERTERS ====================
  static Map<String, dynamic> transactionToMap(TransactionEntity transaction) {
    return {
      'id': transaction.id,
      'userId': transaction.userId,
      'orderId': transaction.orderId,
      'amount': transaction.amount,
      'paymentMethod': transaction.paymentMethod,
      'transactionId': transaction.transactionId,
      'status': transaction.status,
      'providerResponse': transaction.providerResponse,
      'createdAt': transaction.createdAt,
    };
  }

  static TransactionEntity mapToTransaction(Map<String, dynamic> map) {
    return TransactionEntity(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      orderId: map['orderId'] ?? '',
      amount: _parseToDouble(map['amount']) ?? 0.0,
      paymentMethod: map['paymentMethod'] ?? '',
      transactionId: map['transactionId'] ?? '',
      status: map['status'] ?? '',
      providerResponse: map['providerResponse'] ?? '',
      createdAt: map['createdAt'] ?? '',
    );
  }

  // ==================== CONTENT CONVERTERS ====================
  static Map<String, dynamic> contentToMap(ContentEntity content) {
    return {
      'id': content.id,
      'type': content.type,
      'titleEn': content.titleEn,
      'titleNp': content.titleNp,
      'contentEn': content.contentEn,
      'contentNp': content.contentNp,
      'createdAt': content.createdAt,
      'updatedAt': content.updatedAt,
    };
  }

  static ContentEntity mapToContent(Map<String, dynamic> map) {
    return ContentEntity(
      id: map['id'] ?? '',
      type: map['type'] ?? '',
      titleEn: map['titleEn'] ?? '',
      titleNp: map['titleNp'] ?? '',
      contentEn: map['contentEn'] ?? '',
      contentNp: map['contentNp'] ?? '',
      createdAt: map['createdAt'] ?? '',
      updatedAt: map['updatedAt'] ?? '',
    );
  }

  // ==================== DASHBOARD CONVERTERS ====================
  static Map<String, dynamic> dashboardToMap(DashboardEntity dashboard) {
    return {
      'userCount': dashboard.userCount,
      'productCount': dashboard.productCount,
      'orderCount': dashboard.orderCount,
      'revenue': dashboard.revenue,
      'categoryCount': dashboard.categoryCount,
      'bannerCount': dashboard.bannerCount,
      'shortsCount': dashboard.shortsCount,
      'reviewCount': dashboard.reviewCount,
      'topRatedProductCount': dashboard.topRatedProductCount,
      'featuredProductCount': dashboard.featuredProductCount,
      'lowStockProductCount': dashboard.lowStockProductCount,
      'newArrivalCount': dashboard.newArrivalCount,
      'orderStatusCounts': {
        'pending': dashboard.orderStatusCounts.pending,
        'processing': dashboard.orderStatusCounts.processing,
        'shipped': dashboard.orderStatusCounts.shipped,
        'delivered': dashboard.orderStatusCounts.delivered,
        'cancelled': dashboard.orderStatusCounts.cancelled,
        'returned': dashboard.orderStatusCounts.returned,
        'refunded': dashboard.orderStatusCounts.refunded,
      },
      'recentOrders': dashboard.recentOrders
          .map(
            (order) => {
          'id': order.id,
          'userId': order.userId,
          'totalAmount': order.totalAmount,
          'paymentMethod': order.paymentMethod,
          'paymentStatus': order.paymentStatus,
          'orderStatus': order.orderStatus,
          'transactionId': order.transactionId,
          'createdAt': order.createdAt,
          'userName': order.userName,
          'itemCount': order.itemCount,
        },
      )
          .toList(),
      'salesData': dashboard.salesData
          .map((data) => {'date': data.date, 'sales': data.sales})
          .toList(),
      'categoryData': dashboard.categoryData
          .map(
            (data) => {
          'category': data.category,
          'sales': data.sales,
          'percentage': data.percentage,
        },
      )
          .toList(),
    };
  }

  static DashboardEntity mapToDashboard(Map<String, dynamic> map) {
    final orderStatusCountsMap =
        map['orderStatusCounts'] as Map<dynamic, dynamic>? ?? {};
    final orderStatusCounts = OrderStatusCounts(
      pending: orderStatusCountsMap['pending'] ?? 0,
      processing: orderStatusCountsMap['processing'] ?? 0,
      shipped: orderStatusCountsMap['shipped'] ?? 0,
      delivered: orderStatusCountsMap['delivered'] ?? 0,
      cancelled: orderStatusCountsMap['cancelled'] ?? 0,
      returned: orderStatusCountsMap['returned'] ?? 0,
      refunded: orderStatusCountsMap['refunded'] ?? 0,
    );

    final recentOrders = (map['recentOrders'] as List? ?? [])
        .where((item) => item is Map<dynamic, dynamic>)
        .map((orderMap) {
      final order = orderMap as Map<dynamic, dynamic>;
      return RecentOrder(
        id: order['id']?.toString() ?? '',
        userId: order['userId']?.toString() ?? '',
        totalAmount: _parseToDouble(order['totalAmount']) ?? 0.0,
        paymentMethod: order['paymentMethod']?.toString() ?? '',
        paymentStatus: order['paymentStatus']?.toString() ?? '',
        orderStatus: order['orderStatus']?.toString() ?? '',
        transactionId: order['transactionId']?.toString(),
        createdAt: order['createdAt']?.toString() ?? '',
        userName: order['userName']?.toString() ?? '',
        itemCount: order['itemCount'] as int? ?? 0,
      );
    })
        .toList();

    final salesData = (map['salesData'] as List? ?? [])
        .where((item) => item is Map<dynamic, dynamic>)
        .map((dataMap) {
      final data = dataMap as Map<dynamic, dynamic>;
      return SalesData(
        date: data['date']?.toString() ?? '',
        sales: _parseToDouble(data['sales']) ?? 0.0,
      );
    })
        .toList();

    final categoryData = (map['categoryData'] as List? ?? [])
        .where((item) => item is Map<dynamic, dynamic>)
        .map((dataMap) {
      final data = dataMap as Map<dynamic, dynamic>;
      return CategorySalesData(
        category: data['category']?.toString() ?? '',
        sales: _parseToDouble(data['sales']) ?? 0.0,
        percentage: data['percentage'] as int? ?? 0,
      );
    })
        .toList();

    return DashboardEntity(
      userCount: map['userCount'] as int? ?? 0,
      productCount: map['productCount'] as int? ?? 0,
      orderCount: map['orderCount'] as int? ?? 0,
      revenue: _parseToDouble(map['revenue']) ?? 0.0,
      categoryCount: map['categoryCount'] as int? ?? 0,
      bannerCount: map['bannerCount'] as int? ?? 0,
      shortsCount: map['shortsCount'] as int? ?? 0,
      reviewCount: map['reviewCount'] as int? ?? 0,
      topRatedProductCount: map['topRatedProductCount'] as int? ?? 0,
      featuredProductCount: map['featuredProductCount'] as int? ?? 0,
      lowStockProductCount: map['lowStockProductCount'] as int? ?? 0,
      newArrivalCount: map['newArrivalCount'] as int? ?? 0,
      orderStatusCounts: orderStatusCounts,
      recentOrders: recentOrders,
      salesData: salesData,
      categoryData: categoryData,
    );
  }

  // ==================== HELPER METHODS ====================

  /// Safely parses a value to a double
  static double? _parseToDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Safely parses a value to a boolean
  static bool _parseToBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is int) return v == 1;
    if (v is String) return v.toLowerCase() == 'true' || v == '1';
    return false;
  }
}