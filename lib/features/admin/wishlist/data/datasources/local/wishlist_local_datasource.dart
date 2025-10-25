import 'package:hive_flutter/hive_flutter.dart';
import 'package:quick_cart/core/network/proto_buffer_wrapper.dart';
import 'package:quick_cart/core/storage/local/hive_manager.dart';
import 'package:quick_cart/core/utils/proto_serializer.dart';
import '../../models/wishlist_model.dart';
import '../../../../../../../generated/protos/wishlist.pb.dart';

abstract class WishlistLocalDataSource {
  Future<WishlistModel?> getCachedWishlist(String userId);
  Future<void> cacheWishlist(WishlistModel wishlist);
  Future<void> clearCachedWishlist();
  bool hasCachedData(String userId);
}

class WishlistLocalDataSourceImpl implements WishlistLocalDataSource {
  @override
  Future<WishlistModel?> getCachedWishlist(String userId) async {
    try {
      final cacheKey = 'wishlist_$userId';

      final box = Hive.box(HiveManager.wishlistBoxName);
      if (!box.containsKey(cacheKey)) {
        
        return null;
      }

      final rawWrapper = box.get(cacheKey);
      if (rawWrapper == null) {
        return null;
      }

      // FIX: Properly convert Map<dynamic, dynamic> to Map<String, dynamic>
      Map<String, dynamic> wrapperMap;
      if (rawWrapper is Map<String, dynamic>) {
        wrapperMap = rawWrapper;
      } else if (rawWrapper is Map) {
        // Convert Map<dynamic, dynamic> to Map<String, dynamic>
        wrapperMap = Map<String, dynamic>.from(rawWrapper.map(
              (key, value) => MapEntry(key.toString(), value),
        ));
      } else {
        
        return null;
      }

      final protoWrapper = ProtoBufferWrapper.fromJson(wrapperMap);
      final wishlist = ProtoSerializer.deserializeMessage<Wishlist>(
        protoWrapper,
        Wishlist.fromBuffer,
      );

      if (wishlist == null) {
        return null;
      }

      
      return WishlistModel.fromProto(wishlist);
    } catch (e) {
      
      
      return null;
    }
  }

  @override
  Future<void> cacheWishlist(WishlistModel wishlist) async {
    try {
      final cacheKey = 'wishlist_${wishlist.userId}';

      // Convert to proto
      final protoWishlist = wishlist.toProto();

      // Create wrapper
      final wrapper = ProtoBufferWrapper(protoWishlist.writeToBuffer());

      // Ensure we're storing Map<String, dynamic>
      final jsonMap = wrapper.toJson();

      // Save to Hive
      final box = Hive.box(HiveManager.wishlistBoxName);
      await box.put(cacheKey, jsonMap);

      // Update timestamp
      await HiveManager.saveTimestamp(cacheKey);

      
    } catch (e) {
      
      
      rethrow;
    }
  }

  @override
  Future<void> clearCachedWishlist() async {
    try {
      final box = Hive.box(HiveManager.wishlistBoxName);
      await box.clear();
      
    } catch (e) {
      
    }
  }

  @override
  bool hasCachedData(String userId) {
    try {
      final cacheKey = 'wishlist_$userId';
      final box = Hive.box(HiveManager.wishlistBoxName);
      return box.containsKey(cacheKey);
    } catch (e) {
      
      return false;
    }
  }
}