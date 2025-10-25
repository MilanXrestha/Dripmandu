import '../entities/wishlist_entity.dart';
import '../repositories/wishlist_repository.dart';

class WishlistUseCases {
  final WishlistRepository repository;

  WishlistUseCases(this.repository);

  Future<WishlistEntity> getUserWishlist(String userId) async {
    return await repository.getUserWishlist(userId);
  }

  Future<WishlistItemEntity> addToWishlist(String userId, String productId) async {
    
    return await repository.addToWishlist(userId, productId);
  }

  Future<bool> removeFromWishlist(String userId, String itemId) async {
    
    return await repository.removeFromWishlist(userId, itemId);
  }

  Future<bool> clearWishlist(String userId) async {
    
    return await repository.clearWishlist(userId);
  }
}