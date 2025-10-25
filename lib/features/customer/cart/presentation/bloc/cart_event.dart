import 'package:equatable/equatable.dart';
import '../../../../admin/cart/domain/entities/cart_entity.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class CartLoadEvent extends CartEvent {
  const CartLoadEvent();
}

class CartRefreshEvent extends CartEvent {
  const CartRefreshEvent();
}

// NEW: Force refresh (clears cache first)
class CartForceRefreshEvent extends CartEvent {
  const CartForceRefreshEvent();
}

class CartAddItemEvent extends CartEvent {
  final String productId;
  final String? variantId;
  final int quantity;
  final String? size;
  final String? color;

  const CartAddItemEvent({
    required this.productId,
    this.variantId,
    required this.quantity,
    this.size,
    this.color,
  });

  @override
  List<Object?> get props => [productId, variantId, quantity, size, color];
}

class CartUpdateQuantityEvent extends CartEvent {
  final String itemId;
  final int quantity;

  const CartUpdateQuantityEvent({
    required this.itemId,
    required this.quantity,
  });

  @override
  List<Object?> get props => [itemId, quantity];
}

class CartRemoveItemEvent extends CartEvent {
  final String itemId;

  const CartRemoveItemEvent(this.itemId);

  @override
  List<Object?> get props => [itemId];
}

class CartClearEvent extends CartEvent {
  const CartClearEvent();
}

class CartItemTappedEvent extends CartEvent {
  final String productId;
  final String productName;

  const CartItemTappedEvent({
    required this.productId,
    required this.productName,
  });

  @override
  List<Object?> get props => [productId, productName];
}

class CartSyncCompleteEvent extends CartEvent {
  final CartEntity cart;

  const CartSyncCompleteEvent(this.cart);

  @override
  List<Object?> get props => [cart];
}