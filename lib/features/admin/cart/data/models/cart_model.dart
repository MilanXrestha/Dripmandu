import 'dart:math';
import '../../../../../generated/protos/cart.pb.dart';
import '../../domain/entities/cart_entity.dart';

/// Represents a cart item model that extends [CartItemEntity] with additional
/// protobuffer support for serialization and deserialization.
class CartItemModel extends CartItemEntity {
  /// The protobuffer representation of the cart item, if available.
  final CartItem? protoCartItem;

  const CartItemModel({
    required super.id,
    required super.productId,
    super.variantId,
    required super.quantity,
    required super.name,
    required super.price,
    super.discountPrice,
    required super.imageUrl,
    super.size,
    super.color,
    super.priceAdjustment,
    required super.unitPrice,
    required super.totalPrice,
    this.protoCartItem,
  });

  /// Creates a [CartItemModel] from a protobuffer [CartItem].
  factory CartItemModel.fromProto(CartItem pb) {
    return CartItemModel(
      id: pb.id,
      productId: pb.productId,
      variantId: pb.variantId.isNotEmpty ? pb.variantId : null,
      quantity: pb.quantity,
      name: pb.name,
      price: pb.price,
      discountPrice: pb.discountPrice != 0 ? pb.discountPrice : null,
      imageUrl: pb.imageUrl,
      size: pb.size.isNotEmpty ? pb.size : null,
      color: pb.color.isNotEmpty ? pb.color : null,
      priceAdjustment: pb.priceAdjustment != 0 ? pb.priceAdjustment : null,
      unitPrice: pb.unitPrice,
      totalPrice: pb.totalPrice,
      protoCartItem: pb,
    );
  }

  /// Creates a [CartItemModel] from a JSON map.
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      variantId: json['variant_id']?.toString(),
      quantity: json['quantity'] ?? 0,
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: json['discount_price'] != null
          ? (json['discount_price']).toDouble()
          : null,
      imageUrl: json['image_url'] ?? '',
      size: json['size'],
      color: json['color'],
      priceAdjustment: json['price_adjustment'] != null
          ? (json['price_adjustment']).toDouble()
          : null,
      unitPrice: (json['unit_price'] ?? 0).toDouble(),
      totalPrice: (json['total_price'] ?? 0).toDouble(),
      protoCartItem: null,
    );
  }

  /// Checks if the cart item has complete data (non-empty name, positive price, and non-empty image URL).
  bool get hasCompleteData {
    return name.isNotEmpty && price > 0 && imageUrl.isNotEmpty;
  }

  /// Merges this cart item with another [CartItemModel], prioritizing non-empty or non-zero values.
  CartItemModel mergeWith(CartItemModel other) {
    return CartItemModel(
      id: other.id.isNotEmpty ? other.id : id,
      productId: productId,
      variantId: variantId,
      quantity: quantity,
      name: name.isNotEmpty ? name : other.name,
      price: price > 0 ? price : other.price,
      discountPrice: discountPrice ?? other.discountPrice,
      imageUrl: imageUrl.isNotEmpty ? imageUrl : other.imageUrl,
      size: size ?? other.size,
      color: color ?? other.color,
      priceAdjustment: priceAdjustment ?? other.priceAdjustment,
      unitPrice: unitPrice > 0 ? unitPrice : other.unitPrice,
      totalPrice: totalPrice > 0 ? totalPrice : other.totalPrice,
      protoCartItem: other.protoCartItem,
    );
  }

  /// Converts the cart item to its protobuffer representation.
  CartItem toProto() {
    if (protoCartItem != null) return protoCartItem!;

    final pb = CartItem();
    pb.id = id;
    pb.productId = productId;
    pb.variantId = variantId ?? '';
    pb.quantity = quantity;
    pb.name = name;
    pb.price = price;
    pb.discountPrice = discountPrice ?? 0.0;
    pb.imageUrl = imageUrl;
    pb.size = size ?? '';
    pb.color = color ?? '';
    pb.priceAdjustment = priceAdjustment ?? 0.0;
    pb.unitPrice = unitPrice;
    pb.totalPrice = totalPrice;

    return pb;
  }

  /// Creates a [CartItemModel] from a [CartItemEntity].
  factory CartItemModel.fromEntity(CartItemEntity entity) {
    return CartItemModel(
      id: entity.id,
      productId: entity.productId,
      variantId: entity.variantId,
      quantity: entity.quantity,
      name: entity.name,
      price: entity.price,
      discountPrice: entity.discountPrice,
      imageUrl: entity.imageUrl,
      size: entity.size,
      color: entity.color,
      priceAdjustment: entity.priceAdjustment,
      unitPrice: entity.unitPrice,
      totalPrice: entity.totalPrice,
    );
  }
}

/// Represents a cart model that extends [CartEntity] with protobuffer support.
class CartModel extends CartEntity {
  /// The protobuffer representation of the cart, if available.
  final Cart? protoCart;

  const CartModel({
    required super.id,
    required super.userId,
    required super.items,
    required super.total,
    required super.itemCount,
    this.protoCart,
  });

  /// Creates a [CartModel] from a protobuffer [Cart].
  factory CartModel.fromProto(Cart pb) {
    final items = pb.items
        .map((item) => CartItemModel.fromProto(item))
        .toList();

    return CartModel(
      id: pb.id,
      userId: pb.userId,
      items: items,
      total: pb.total,
      itemCount: pb.itemCount,
      protoCart: pb,
    );
  }

  /// Creates a [CartModel] from a JSON map.
  factory CartModel.fromJson(Map<String, dynamic> json) {
    final List<CartItemModel> items = [];
    if (json['items'] != null && json['items'] is List) {
      for (var itemJson in json['items']) {
        if (itemJson is Map<String, dynamic>) {
          items.add(CartItemModel.fromJson(itemJson));
        }
      }
    }

    return CartModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      items: items,
      total: (json['total'] ?? 0).toDouble(),
      itemCount: json['item_count'] ?? 0,
      protoCart: null,
    );
  }

  /// Converts the cart to its protobuffer representation.
  Cart toProto() {
    if (protoCart != null) return protoCart!;

    final pb = Cart();
    pb.id = id;
    pb.userId = userId;
    pb.total = total;
    pb.itemCount = itemCount;

    for (var item in items) {
      if (item is CartItemModel) {
        pb.items.add(item.toProto());
      }
    }

    return pb;
  }
}
