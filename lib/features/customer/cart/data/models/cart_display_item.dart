import '../../../../admin/cart/domain/entities/cart_entity.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';

/// Display model that combines cart item with full product details
class CartDisplayItem {
  final CartItemEntity cartItem;
  final ProductEntity product;

  const CartDisplayItem({
    required this.cartItem,
    required this.product,
  });

  String get id => cartItem.id;
  String get productId => cartItem.productId;
  int get quantity => cartItem.quantity;

  // Product details (supports both languages)
  String get nameEn => product.nameEn;
  String get nameNp => product.nameNp;
  double get price => product.price;
  double? get discountPrice => product.discountPrice;
  String get imageUrl => product.images.isNotEmpty
      ? product.images.first.imageUrl
      : '';

  // Cart-specific details
  double get unitPrice => cartItem.unitPrice;
  double get totalPrice => cartItem.totalPrice;
  String? get size => cartItem.size;
  String? get color => cartItem.color;

  // Helper getters
  bool get hasDiscount =>
      discountPrice != null &&
          discountPrice! > 0 &&
          discountPrice! < price;

  double get displayPrice => hasDiscount ? discountPrice! : price;

  int get discountPercentage => hasDiscount
      ? (((price - discountPrice!) / price) * 100).round()
      : 0;
}