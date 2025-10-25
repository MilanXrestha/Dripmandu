import '../entities/cart_entity.dart';
import '../repositories/cart_repository.dart';

/// Encapsulates the business logic for cart-related operations.
///
/// This class provides a clean interface for interacting with the cart repository,
/// handling operations such as fetching, adding, updating, removing, and clearing
/// cart items, as well as forcing a cart refresh.
class CartUseCases {
  /// The repository responsible for cart data operations.
  final CartRepository repository;

  CartUseCases(this.repository);

  /// Retrieves the cart for a specific user.
  ///
  /// [userId] The unique identifier of the user.
  /// Returns a [CartEntity] representing the user's cart.
  Future<CartEntity> getUserCart(String userId) async {
    return await repository.getUserCart(userId);
  }

  /// Adds a new item to the user's cart.
  ///
  /// [userId] The unique identifier of the user.
  /// [productId] The unique identifier of the product.
  /// [variantId] The optional identifier for a product variant.
  /// [quantity] The number of items to add.
  /// Returns a [CartItemEntity] representing the added cart item.
  Future<CartItemEntity> addToCart(
    String userId,
    String productId,
    String? variantId,
    int quantity,
  ) async {
    return await repository.addToCart(userId, productId, variantId, quantity);
  }

  /// Updates the quantity of an existing cart item.
  ///
  /// [userId] The unique identifier of the user.
  /// [itemId] The unique identifier of the cart item.
  /// [quantity] The new quantity for the cart item.
  /// Returns a [CartItemEntity] representing the updated cart item.
  Future<CartItemEntity> updateCartItem(
    String userId,
    String itemId,
    int quantity,
  ) async {
    return await repository.updateCartItem(userId, itemId, quantity);
  }

  /// Removes an item from the user's cart.
  ///
  /// [userId] The unique identifier of the user.
  /// [itemId] The unique identifier of the cart item to remove.
  /// Returns a [bool] indicating whether the removal was successful.
  Future<bool> removeCartItem(String userId, String itemId) async {
    return await repository.removeCartItem(userId, itemId);
  }

  /// Clears all items from the user's cart.
  ///
  /// [userId] The unique identifier of the user.
  /// Returns a [bool] indicating whether the cart was successfully cleared.
  Future<bool> clearCart(String userId) async {
    return await repository.clearCart(userId);
  }

  /// Forces a refresh of the user's cart by clearing the cache and fetching fresh data.
  ///
  /// [userId] The unique identifier of the user.
  /// Returns a [CartEntity] representing the freshly fetched cart.
  Future<CartEntity> forceRefreshCart(String userId) async {
    return await repository.forceRefreshCart(userId);
  }
}
