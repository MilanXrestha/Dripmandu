import 'package:equatable/equatable.dart';

/// Represents a single item in a shopping cart.
class CartItemEntity extends Equatable {
  /// Unique identifier for the cart item.
  final String id;

  /// Identifier for the associated product.
  final String productId;

  /// Optional identifier for a specific product variant.
  final String? variantId;

  /// Quantity of the item in the cart.
  final int quantity;

  /// Name of the product.
  final String name;

  /// Original price of the item.
  final double price;

  /// Optional discounted price of the item, if applicable.
  final double? discountPrice;

  /// URL of the product image.
  final String imageUrl;

  /// Optional size of the product, if applicable.
  final String? size;

  /// Optional color of the product, if applicable.
  final String? color;

  /// Optional price adjustment for customizations or fees.
  final double? priceAdjustment;

  /// Price per unit of the item, after adjustments.
  final double unitPrice;

  /// Total price for the item (unitPrice * quantity).
  final double totalPrice;

  const CartItemEntity({
    required this.id,
    required this.productId,
    this.variantId,
    required this.quantity,
    required this.name,
    required this.price,
    this.discountPrice,
    required this.imageUrl,
    this.size,
    this.color,
    this.priceAdjustment,
    required this.unitPrice,
    required this.totalPrice,
  });

  /// List of properties used for equality comparison.
  @override
  List<Object?> get props => [
    id,
    productId,
    variantId,
    quantity,
    name,
    price,
    discountPrice,
    imageUrl,
    size,
    color,
    priceAdjustment,
    unitPrice,
    totalPrice,
  ];
}

/// Represents a user's shopping cart containing multiple items.
class CartEntity extends Equatable {
  /// Unique identifier for the cart.
  final String id;

  /// Identifier for the user owning the cart.
  final String userId;

  /// List of items in the cart.
  final List<CartItemEntity> items;

  /// Total cost of all items in the cart.
  final double total;

  /// Total number of items in the cart.
  final int itemCount;

  const CartEntity({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.itemCount,
  });

  /// List of properties used for equality comparison.
  @override
  List<Object?> get props => [id, userId, items, total, itemCount];
}
