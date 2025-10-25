import '../entities/cart_entity.dart';

/// Abstract interface for cart-related repository operations.
///
/// Defines methods for managing cart data, including fetching, adding, updating,
/// removing, and clearing cart items, as well as forcing a cart refresh.
abstract class CartRepository {
  /// Retrieves the cart for a given user.
  Future<CartEntity> getUserCart(String userId);

  /// Adds a product to the cart with the specified quantity and optional variant.
  Future<CartItemEntity> addToCart(
    String userId,
    String productId,
    String? variantId,
    int quantity,
  );

  /// Updates the quantity of a specific cart item.
  Future<CartItemEntity> updateCartItem(
    String userId,
    String itemId,
    int quantity,
  );

  /// Removes a specific item from the cart.
  Future<bool> removeCartItem(String userId, String itemId);

  /// Clears the entire cart for a given user.
  Future<bool> clearCart(String userId);

  /// Forces a refresh of the cart by clearing the cache and fetching fresh data.
  Future<CartEntity> forceRefreshCart(String userId);
}
