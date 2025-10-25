import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../admin/wishlist/domain/entities/wishlist_entity.dart';

/// Display model that combines wishlist item with full product details
/// This model enriches wishlist items with complete product information
/// including multilingual support for product names
class WishlistDisplayItem {
  final WishlistItemEntity wishlistItem;
  final ProductEntity product;

  const WishlistDisplayItem({
    required this.wishlistItem,
    required this.product,
  });

  /// Unique identifier for the wishlist item
  String get id => wishlistItem.id;

  /// Product identifier reference
  String get productId => wishlistItem.productId;

  /// Product name in English
  String get nameEn => product.nameEn;

  /// Product name in Nepali
  String get nameNp => product.nameNp;

  /// Original product price
  double get price => product.price;

  /// Discounted price if available
  double? get discountPrice => product.discountPrice;

  /// Primary product image URL
  /// Returns empty string if no images are available
  String get imageUrl =>
      product.images.isNotEmpty ? product.images.first.imageUrl : '';

  /// Checks if product has a valid discount
  /// Validates that discount price exists, is greater than 0, and less than original price
  bool get hasDiscount =>
      discountPrice != null && discountPrice! > 0 && discountPrice! < price;

  /// Returns the effective display price
  /// Uses discount price if available, otherwise returns original price
  double get displayPrice => hasDiscount ? discountPrice! : price;

  /// Calculates discount percentage
  /// Returns 0 if no discount is available
  int get discountPercentage =>
      hasDiscount ? (((price - discountPrice!) / price) * 100).round() : 0;
}
