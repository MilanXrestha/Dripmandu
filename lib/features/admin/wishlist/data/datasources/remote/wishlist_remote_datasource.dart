import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/wishlist_model.dart';
import '../../../../../../../generated/protos/wishlist.pb.dart';

abstract class WishlistRemoteDataSource {
  Future<WishlistModel> getUserWishlist(String userId);
  Future<WishlistItemModel> addToWishlist(String userId, String productId);
  Future<bool> removeFromWishlist(String userId, String itemId);
  Future<bool> clearWishlist(String userId);
}

class WishlistRemoteDataSourceImpl implements WishlistRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  WishlistRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<WishlistModel> getUserWishlist(String userId) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.wishlist}';

      

      try {
        // Try JSON first as it seems more reliable
        final response = await dio.get(url);

        if (response.statusCode == 200) {
          
          return WishlistModel.fromJson(response.data);
        } else {
          throw ServerException(
              message: 'Error fetching wishlist: ${response.statusCode}');
        }
      } catch (jsonError) {
        

        // Try Protocol Buffer as fallback
        try {
          final response = await _protoClient.getProto<Wishlist>(
            url,
            Wishlist.fromBuffer,
          );

          
          return WishlistModel.fromProto(response.message);
        } catch (protoError) {
          
          throw ServerException(message: 'Error fetching wishlist: $protoError');
        }
      }
    } catch (e) {
      
      throw ServerException(message: 'Error fetching wishlist: $e');
    }
  }

  @override
  Future<WishlistItemModel> addToWishlist(
      String userId, String productId) async {
    try {
      // VALIDATE productId
      if (productId.isEmpty) {
        throw ServerException(message: 'Product ID cannot be empty');
      }

      
      
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.wishlist}';

      // Create request data
      final requestData = {
        'product_id': productId,
      };

      

      // Try direct JSON approach first
      final response = await dio.post(
        url,
        data: requestData,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        
        return WishlistItemModel.fromJson(response.data);
      } else {
        throw ServerException(
            message: 'Error adding to wishlist: ${response.statusCode}');
      }
    } on DioException catch (e) {
      
      
      
      

      final errorMessage = e.response?.data?.toString() ??
          e.message ??
          'Unknown error';
      throw ServerException(message: 'Failed to add to wishlist: $errorMessage');
    } catch (e) {
      
      throw ServerException(message: 'Error adding to wishlist: $e');
    }
  }

  @override
  Future<bool> removeFromWishlist(String userId, String itemId) async {
    try {
      if (itemId.isEmpty) {
        throw ServerException(message: 'Item ID cannot be empty');
      }

      

      final url = '${ApiConstants.baseUrl}${ApiConstants.wishlist}/$itemId';

      final response = await dio.delete(url);

      

      return response.statusCode == 200;
    } catch (e) {
      
      throw ServerException(message: 'Error removing from wishlist: $e');
    }
  }

  @override
  Future<bool> clearWishlist(String userId) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.wishlist}';

      final response = await dio.delete(url);

      

      return response.statusCode == 200;
    } catch (e) {
      
      throw ServerException(message: 'Error clearing wishlist: $e');
    }
  }
}