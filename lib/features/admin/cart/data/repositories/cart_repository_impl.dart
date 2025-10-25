import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../../../../core/utils/token_manager.dart';
import '../../domain/entities/cart_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/local/cart_local_datasource.dart';
import '../datasources/remote/cart_remote_datasource.dart';
import '../models/cart_model.dart';

/// Implementation of [CartRepository] for managing cart-related operations.
///
/// This class handles fetching, updating, and caching cart data, integrating
/// both remote and local data sources while considering network connectivity.
class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remoteDataSource;
  final CartLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  CartRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  /// Retrieves the user's cart, prioritizing cached data if valid, otherwise fetching from remote.
  @override
  Future<CartEntity> getUserCart(String userId) async {
    // Retrieve backend user ID for consistent caching.
    final backendUserId = await TokenManager.getBackendUserId();
    final cacheUserId = backendUserId ?? userId;

    // Validate cache integrity before attempting to use it.
    if (await localDataSource.validateCacheIntegrity(cacheUserId)) {
      final cachedCart = await localDataSource.getCachedCart(cacheUserId);

      if (cachedCart != null) {
        // Update cache in the background to ensure freshness.
        _updateCacheInBackground(cacheUserId);
        return cachedCart;
      }
    }

    // Fetch from remote if no valid cache is available.
    try {
      if (await networkInfo.isConnected) {
        final cart = await remoteDataSource.getUserCart(userId);

        // Cache the retrieved cart using the backend user ID.
        final cartToCache = CartModel(
          id: cart.id,
          userId: cacheUserId,
          items: cart.items,
          total: cart.total,
          itemCount: cart.itemCount,
        );

        await localDataSource.cacheCart(cartToCache);
        return cart;
      } else {
        // Return an empty cart if no internet connection is available.
        return _emptyCart(userId);
      }
    } catch (e) {
      // Return an empty cart on error to avoid blocking the user.
      return _emptyCart(userId);
    }
  }

  /// Updates the cache in the background with fresh data from the remote source.
  void _updateCacheInBackground(String cacheUserId) async {
    try {
      if (await networkInfo.isConnected) {
        final cart = await remoteDataSource.getUserCart(cacheUserId);

        final cartToCache = CartModel(
          id: cart.id,
          userId: cacheUserId,
          items: cart.items,
          total: cart.total,
          itemCount: cart.itemCount,
        );

        await localDataSource.cacheCart(cartToCache);
      }
    } catch (e) {
      // Non-critical failure; background update errors are logged but not propagated.
    }
  }

  /// Adds an item to the user's cart and updates the cache.
  @override
  Future<CartItemEntity> addToCart(
    String userId,
    String productId,
    String? variantId,
    int quantity,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final cartItem = await remoteDataSource.addToCart(
          userId,
          productId,
          variantId,
          quantity,
        );

        // Invalidate cache to ensure it reflects the latest state.
        final backendUserId = await TokenManager.getBackendUserId();
        if (backendUserId != null) {
          await localDataSource.clearUserCart(backendUserId);
          _updateCacheInBackground(backendUserId);
        }

        return cartItem;
      } on ServerException catch (e) {
        throw Exception(e.message);
      } catch (e) {
        throw Exception('Failed to add to cart');
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  /// Updates the quantity of a cart item and refreshes the cache.
  @override
  Future<CartItemEntity> updateCartItem(
    String userId,
    String itemId,
    int quantity,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final cartItem = await remoteDataSource.updateCartItem(
          userId,
          itemId,
          quantity,
        );

        // Update cache optimistically to reflect the new quantity.
        final backendUserId = await TokenManager.getBackendUserId();
        final cacheUserId = backendUserId ?? userId;
        await _updateCacheAfterUpdate(cacheUserId, itemId, quantity);

        return cartItem;
      } on ServerException catch (e) {
        throw Exception(e.message);
      } catch (e) {
        throw Exception('Failed to update cart');
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  /// Updates the cache after a cart item quantity change.
  Future<void> _updateCacheAfterUpdate(
    String userId,
    String itemId,
    int quantity,
  ) async {
    try {
      final cached = await localDataSource.getCachedCart(userId);
      if (cached != null) {
        // Update the specific cart item with the new quantity.
        final updatedItems = cached.items.map((item) {
          if (item.id == itemId) {
            return CartItemModel(
              id: item.id,
              productId: item.productId,
              variantId: item.variantId,
              quantity: quantity,
              name: item.name,
              price: item.price,
              discountPrice: item.discountPrice,
              imageUrl: item.imageUrl,
              size: item.size,
              color: item.color,
              priceAdjustment: item.priceAdjustment,
              unitPrice: item.unitPrice,
              totalPrice: item.unitPrice * quantity,
            );
          }
          return item as CartItemModel;
        }).toList();

        // Recalculate the cart total.
        final newTotal = updatedItems.fold(
          0.0,
          (sum, item) => sum + item.totalPrice,
        );

        final updatedCart = CartModel(
          id: cached.id,
          userId: cached.userId,
          items: updatedItems,
          total: newTotal,
          itemCount: updatedItems.length,
        );

        await localDataSource.cacheCart(updatedCart);
      }
    } catch (e) {
      // Cache update failures are logged but not propagated.
    }
  }

  /// Removes a cart item and updates the cache accordingly.
  @override
  Future<bool> removeCartItem(String userId, String itemId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.removeCartItem(userId, itemId);

        if (result) {
          // Update cache by removing the item.
          final backendUserId = await TokenManager.getBackendUserId();
          final cacheUserId = backendUserId ?? userId;
          await _updateCacheAfterRemove(cacheUserId, itemId);
        }

        return result;
      } on ServerException catch (e) {
        throw Exception(e.message);
      } catch (e) {
        throw Exception('Failed to remove item');
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  /// Updates the cache after removing a cart item.
  Future<void> _updateCacheAfterRemove(String userId, String itemId) async {
    try {
      final cached = await localDataSource.getCachedCart(userId);
      if (cached != null) {
        // Remove the specified item from the cached cart.
        final updatedItems = cached.items
            .where((item) => item.id != itemId)
            .cast<CartItemModel>()
            .toList();

        // Recalculate the cart total.
        final newTotal = updatedItems.fold(
          0.0,
          (sum, item) => sum + item.totalPrice,
        );

        final updatedCart = CartModel(
          id: cached.id,
          userId: cached.userId,
          items: updatedItems,
          total: newTotal,
          itemCount: updatedItems.length,
        );

        await localDataSource.cacheCart(updatedCart);
      }
    } catch (e) {
      // Cache update failures are logged but not propagated.
    }
  }

  /// Clears the user's cart and its associated cache.
  @override
  Future<bool> clearCart(String userId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.clearCart(userId);

        if (result) {
          // Clear the local cache for the user.
          final backendUserId = await TokenManager.getBackendUserId();
          final cacheUserId = backendUserId ?? userId;
          await localDataSource.clearUserCart(cacheUserId);
        }

        return result;
      } on ServerException catch (e) {
        throw Exception(e.message);
      } catch (e) {
        throw Exception('Failed to clear cart');
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  /// Cleans up expired caches to maintain storage efficiency.
  Future<void> cleanupCache() async {
    try {
      await localDataSource.cleanupExpiredCaches();
    } catch (e) {
      // Cache cleanup failures are logged but not propagated.
    }
  }

  /// Clears the local cache for a specific user.
  @override
  Future<void> clearLocalCache(String userId) async {
    try {
      // Retrieve backend user ID for consistent caching.
      final backendUserId = await TokenManager.getBackendUserId();
      final cacheUserId = backendUserId ?? userId;

      await localDataSource.clearUserCart(cacheUserId);
    } catch (e) {
      // Cache clearing failures are logged but not propagated.
    }
  }

  /// Forces a refresh of the cart by clearing the cache and fetching fresh data.
  @override
  Future<CartEntity> forceRefreshCart(String userId) async {
    // Retrieve backend user ID for consistent caching.
    final backendUserId = await TokenManager.getBackendUserId();
    final cacheUserId = backendUserId ?? userId;

    // Clear cache before fetching fresh data.
    await localDataSource.clearUserCart(cacheUserId);

    // Fetch fresh data from the backend.
    if (await networkInfo.isConnected) {
      try {
        final cart = await remoteDataSource.getUserCart(userId);

        // Cache the fresh data.
        final cartToCache = CartModel(
          id: cart.id,
          userId: cacheUserId,
          items: cart.items,
          total: cart.total,
          itemCount: cart.itemCount,
        );

        await localDataSource.cacheCart(cartToCache);
        return cart;
      } catch (e) {
        return _emptyCart(userId);
      }
    } else {
      return _emptyCart(userId);
    }
  }

  /// Creates an empty cart model for the specified user.
  CartModel _emptyCart(String userId) {
    return CartModel(
      id: '',
      userId: userId,
      items: const [],
      total: 0.0,
      itemCount: 0,
    );
  }
}
