import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../../../../core/utils/token_manager.dart'; // ADD THIS
import '../../domain/entities/wishlist_entity.dart';
import '../../domain/repositories/wishlist_repository.dart';
import '../datasources/local/wishlist_local_datasource.dart';
import '../datasources/remote/wishlist_remote_datasource.dart';
import '../models/wishlist_model.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  final WishlistRemoteDataSource remoteDataSource;
  final WishlistLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  WishlistRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<WishlistEntity> getUserWishlist(String userId) async {
    

    // Get backend user ID for cache (most important change!)
    final backendUserId = await TokenManager.getBackendUserId();
    final cacheUserId = backendUserId ?? userId;

    

    // Try cache first
    final cachedWishlist = await localDataSource.getCachedWishlist(cacheUserId);

    if (cachedWishlist != null) {
      

      // Update from remote in background
      _updateCacheInBackground(cacheUserId);

      return cachedWishlist;
    }

    // No cache, fetch from remote
    
    try {
      if (await networkInfo.isConnected) {
        final wishlist = await remoteDataSource.getUserWishlist(userId);

        // Cache with backend user ID
        final wishlistToCache = WishlistModel(
          id: wishlist.id,
          userId: cacheUserId, // Use backend ID for cache
          items: wishlist.items,
          itemCount: wishlist.itemCount,
        );

        await localDataSource.cacheWishlist(wishlistToCache);

        return wishlist;
      } else {
        return WishlistModel(
          id: '',
          userId: userId,
          items: const [],
          itemCount: 0,
        );
      }
    } catch (e) {
      

      return WishlistModel(
        id: '',
        userId: userId,
        items: const [],
        itemCount: 0,
      );
    }
  }

  void _updateCacheInBackground(String cacheUserId) async {
    try {
      if (await networkInfo.isConnected) {
        

        // Fetch from remote
        final wishlist = await remoteDataSource.getUserWishlist(cacheUserId);

        // Ensure we're using the cache user ID
        final wishlistToCache = WishlistModel(
          id: wishlist.id,
          userId: cacheUserId,
          items: wishlist.items,
          itemCount: wishlist.itemCount,
        );

        await localDataSource.cacheWishlist(wishlistToCache);
        
      }
    } catch (e) {
      
    }
  }

  @override
  Future<WishlistItemEntity> addToWishlist(String userId, String productId) async {
    

    if (await networkInfo.isConnected) {
      try {
        final wishlistItem = await remoteDataSource.addToWishlist(userId, productId);
        

        // Invalidate cache to force refresh
        final backendUserId = await TokenManager.getBackendUserId();
        if (backendUserId != null) {
          
          _updateCacheInBackground(backendUserId);
        }

        return wishlistItem;
      } on ServerException catch (e) {
        
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<bool> removeFromWishlist(String userId, String itemId) async {
    

    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.removeFromWishlist(userId, itemId);

        if (result) {
          

          // CRITICAL: Invalidate cache and force refresh
          final backendUserId = await TokenManager.getBackendUserId();
          final cacheUserId = backendUserId ?? userId;

          

          // Option 1: Clear cache completely (forces fresh fetch next time)
          await localDataSource.clearCachedWishlist();

          // Option 2: Or update cache immediately
          // await _updateCacheAfterRemove(cacheUserId, itemId);
        }

        return result;
      } on ServerException catch (e) {
        
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }



  @override
  Future<bool> clearWishlist(String userId) async {
    

    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.clearWishlist(userId);

        if (result) {
          

          // Clear local cache
          await localDataSource.clearCachedWishlist();
          
        }

        return result;
      } on ServerException catch (e) {
        
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }
}