import '../entities/wishlist_entity.dart';

abstract class WishlistRepository {
  Future<WishlistEntity> getUserWishlist(String userId);

  Future<WishlistItemEntity> addToWishlist(String userId, String productId);

  Future<bool> removeFromWishlist(String userId, String itemId);

  Future<bool> clearWishlist(String userId);
}
