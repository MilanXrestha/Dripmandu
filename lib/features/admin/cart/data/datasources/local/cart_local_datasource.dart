import 'package:hive_flutter/hive_flutter.dart';
import 'package:quick_cart/core/network/proto_buffer_wrapper.dart';
import 'package:quick_cart/core/storage/local/hive_manager.dart';
import 'package:quick_cart/core/utils/proto_serializer.dart';
import '../../models/cart_model.dart';
import '../../../../../../../generated/protos/cart.pb.dart';

/// Abstract interface for local cart data source operations.
///
/// Defines methods for managing cart data in local storage, including caching,
/// retrieval, validation, and cleanup operations.
abstract class CartLocalDataSource {
  /// Retrieves the cached cart for a given user ID.
  Future<CartModel?> getCachedCart(String userId);

  /// Caches a cart for a given user.
  Future<void> cacheCart(CartModel cart);

  /// Clears all cached carts.
  Future<void> clearCachedCart();

  /// Clears the cached cart for a specific user.
  Future<void> clearUserCart(String userId);

  /// Checks if valid cached data exists for a given user.
  bool hasCachedData(String userId);

  /// Validates the integrity of the cache for a given user.
  Future<bool> validateCacheIntegrity(String userId);

  /// Cleans up expired caches.
  Future<void> cleanupExpiredCaches();

  /// Returns the total number of cached cart entries.
  int getCacheSize();

  /// Retrieves a list of user IDs with cached carts.
  Future<List<String>> getCachedUserIds();

  /// Debug method to print cached cart information (for development purposes).
  Future<void> debugPrintCachedCarts();
}

/// Implementation of the [CartLocalDataSource] interface using Hive for local storage.
class CartLocalDataSourceImpl implements CartLocalDataSource {
  @override
  Future<CartModel?> getCachedCart(String userId) async {
    try {
      final cacheKey = 'cart_$userId';
      final box = Hive.box(HiveManager.cartsBoxName);

      // Check if cache key exists
      if (!box.containsKey(cacheKey)) {
        return null;
      }

      final rawWrapper = box.get(cacheKey);

      // Handle null cache value
      if (rawWrapper == null) {
        await box.delete(cacheKey);
        return null;
      }

      // Ensure proper type casting for wrapper
      final Map<String, dynamic> wrapper;

      try {
        if (rawWrapper is Map<String, dynamic>) {
          wrapper = rawWrapper;
        } else if (rawWrapper is Map) {
          wrapper = Map<String, dynamic>.from(
            rawWrapper.map((key, value) => MapEntry(key.toString(), value)),
          );
        } else {
          await box.delete(cacheKey);
          return null;
        }
      } catch (castError) {
        await box.delete(cacheKey);
        return null;
      }

      // Validate wrapper structure
      if (!wrapper.containsKey('proto_data') ||
          !wrapper.containsKey('format_version')) {
        await box.delete(cacheKey);
        return null;
      }

      // Deserialize from Protocol Buffer
      try {
        final protoWrapper = ProtoBufferWrapper.fromJson(wrapper);
        final cart = ProtoSerializer.deserializeMessage<Cart>(
          protoWrapper,
          Cart.fromBuffer,
        );

        if (cart == null) {
          await box.delete(cacheKey);
          return null;
        }

        return CartModel.fromProto(cart);
      } catch (deserializeError) {
        await box.delete(cacheKey);
        return null;
      }
    } catch (e, stackTrace) {
      // Clear corrupted cache
      try {
        final cacheKey = 'cart_$userId';
        final box = Hive.box(HiveManager.cartsBoxName);
        await box.delete(cacheKey);
      } catch (clearError) {
        // Ignore cleanup errors
      }

      return null;
    }
  }

  @override
  Future<void> cacheCart(CartModel cart) async {
    try {
      final cacheKey = 'cart_${cart.userId}';

      // Convert model to proto message
      final protoCart = cart.toProto();

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(protoCart.writeToBuffer());

      // Save to Hive box
      final box = Hive.box(HiveManager.cartsBoxName);
      await box.put(cacheKey, wrapper.toJson());

      // Update timestamp
      await HiveManager.saveTimestamp(cacheKey);
    } catch (e, stackTrace) {
      rethrow;
    }
  }

  @override
  Future<void> clearCachedCart() async {
    try {
      final box = Hive.box(HiveManager.cartsBoxName);
      final keysToDelete = <String>[];

      // Collect all cart keys
      for (var key in box.keys) {
        if (key.toString().startsWith('cart_')) {
          keysToDelete.add(key.toString());
        }
      }

      // Delete all cart entries
      for (var key in keysToDelete) {
        await box.delete(key);
      }
    } catch (e) {
      // Ignore errors during cleanup
    }
  }

  @override
  Future<void> clearUserCart(String userId) async {
    try {
      final cacheKey = 'cart_$userId';
      final box = Hive.box(HiveManager.cartsBoxName);

      // Delete cache for specific user if it exists
      if (box.containsKey(cacheKey)) {
        await box.delete(cacheKey);
      }
    } catch (e) {
      // Ignore errors during cleanup
    }
  }

  @override
  bool hasCachedData(String userId) {
    try {
      final cacheKey = 'cart_$userId';
      final box = Hive.box(HiveManager.cartsBoxName);

      // Check if key exists
      if (!box.containsKey(cacheKey)) {
        return false;
      }

      // Check timestamp validity
      final timestamp = HiveManager.getTimestamp(cacheKey);
      if (timestamp == null) {
        return false;
      }

      final now = DateTime.now();
      final difference = now.difference(timestamp);

      // Validate cache based on default cache validity (30 minutes)
      return difference.inMinutes < HiveManager.defaultCacheValidity;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> validateCacheIntegrity(String userId) async {
    try {
      final cacheKey = 'cart_$userId';
      final box = Hive.box(HiveManager.cartsBoxName);

      // Check if cache key exists
      if (!box.containsKey(cacheKey)) {
        return false;
      }

      final rawData = box.get(cacheKey);
      if (rawData == null) {
        return false;
      }

      // Validate cache data structure
      if (rawData is! Map) {
        await box.delete(cacheKey);
        return false;
      }

      final Map<String, dynamic> data;

      try {
        if (rawData is Map<String, dynamic>) {
          data = rawData;
        } else {
          data = Map<String, dynamic>.from(rawData);
        }
      } catch (e) {
        await box.delete(cacheKey);
        return false;
      }

      return true;
    } catch (e) {
      try {
        final cacheKey = 'cart_$userId';
        final box = Hive.box(HiveManager.cartsBoxName);
        await box.delete(cacheKey);
      } catch (_) {}
      return false;
    }
  }

  @override
  int getCacheSize() {
    try {
      final box = Hive.box(HiveManager.cartsBoxName);
      return box.length;
    } catch (e) {
      return 0;
    }
  }

  @override
  Future<List<String>> getCachedUserIds() async {
    try {
      final box = Hive.box(HiveManager.cartsBoxName);
      final userIds = <String>[];

      // Extract user IDs from cache keys
      for (var key in box.keys) {
        final keyStr = key.toString();
        if (keyStr.startsWith('cart_')) {
          final userId = keyStr.replaceFirst('cart_', '');
          userIds.add(userId);
        }
      }

      return userIds;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> cleanupExpiredCaches() async {
    try {
      final box = Hive.box(HiveManager.cartsBoxName);
      final keysToDelete = <String>[];

      // Identify expired caches
      for (var key in box.keys) {
        final keyStr = key.toString();
        if (keyStr.startsWith('cart_')) {
          final userId = keyStr.replaceFirst('cart_', '');
          if (!hasCachedData(userId)) {
            keysToDelete.add(keyStr);
          }
        }
      }

      // Delete expired cache entries
      for (var key in keysToDelete) {
        await box.delete(key);
      }
    } catch (e) {
      // Ignore errors during cleanup
    }
  }

  @override
  Future<void> debugPrintCachedCarts() async {
    try {
      final box = Hive.box(HiveManager.cartsBoxName);
      for (var key in box.keys) {
        final keyStr = key.toString();
        if (keyStr.startsWith('cart_')) {
          final userId = keyStr.replaceFirst('cart_', '');
          final timestamp = HiveManager.getTimestamp(keyStr);
          final isValid = hasCachedData(userId);
        }
      }
    } catch (e) {
      // Ignore errors during debug operation
    }
  }
}
