import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/cart_model.dart';
import '../../../../../../../generated/protos/cart.pb.dart';

/// Abstract interface for remote cart data source operations.
///
/// Defines methods for interacting with the cart API, including fetching,
/// adding, updating, removing, and clearing cart items.
abstract class CartRemoteDataSource {
  /// Retrieves the cart for a given user.
  Future<CartModel> getUserCart(String userId);

  /// Adds a product to the cart.
  Future<CartItemModel> addToCart(
    String userId,
    String productId,
    String? variantId,
    int quantity,
  );

  /// Updates the quantity of a cart item.
  Future<CartItemModel> updateCartItem(
    String userId,
    String itemId,
    int quantity,
  );

  /// Removes a specific item from the cart.
  Future<bool> removeCartItem(String userId, String itemId);

  /// Clears the entire cart for a given user.
  Future<bool> clearCart(String userId);
}

/// Implementation of the [CartRemoteDataSource] interface using Dio for HTTP requests.
class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  /// Constructor that initializes the Dio instance and ProtoApiClient.
  CartRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<CartModel> getUserCart(String userId) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.cart}';

      // Attempt JSON request first
      try {
        final response = await dio.get(
          url,
          options: Options(
            headers: {'Content-Type': 'application/json'},
            validateStatus: (status) => status != null && status < 500,
          ),
        );

        if (response.statusCode == 200) {
          // Handle both direct and wrapped response data
          final data = response.data;
          if (data is Map<String, dynamic>) {
            if (data.containsKey('data') && data['data'] is Map) {
              return CartModel.fromJson(data['data'] as Map<String, dynamic>);
            }
            return CartModel.fromJson(data);
          }

          throw ServerException(message: 'Invalid cart response format');
        } else if (response.statusCode == 404) {
          // Return empty cart if no cart exists
          return CartModel(
            id: '',
            userId: userId,
            items: const [],
            total: 0.0,
            itemCount: 0,
          );
        } else {
          throw ServerException(
            message: 'Error fetching cart: ${response.statusCode}',
          );
        }
      } catch (jsonError) {
        if (jsonError is ServerException) rethrow;

        // Fallback to Protocol Buffer request
        try {
          final response = await _protoClient.getProto<Cart>(
            url,
            Cart.fromBuffer,
          );

          return CartModel.fromProto(response.message);
        } catch (protoError) {
          // Return empty cart on failure
          return CartModel(
            id: '',
            userId: userId,
            items: const [],
            total: 0.0,
            itemCount: 0,
          );
        }
      }
    } on DioException catch (e) {
      // Return empty cart on network errors
      return CartModel(
        id: '',
        userId: userId,
        items: const [],
        total: 0.0,
        itemCount: 0,
      );
    } catch (e) {
      // Return empty cart on unexpected errors
      return CartModel(
        id: '',
        userId: userId,
        items: const [],
        total: 0.0,
        itemCount: 0,
      );
    }
  }

  @override
  Future<CartItemModel> addToCart(
    String userId,
    String productId,
    String? variantId,
    int quantity,
  ) async {
    try {
      // Validate input parameters
      if (productId.isEmpty) {
        throw ServerException(message: 'Product ID cannot be empty');
      }

      if (quantity < 1) {
        throw ServerException(message: 'Quantity must be at least 1');
      }

      final url = '${ApiConstants.baseUrl}${ApiConstants.cart}';

      // Create request data
      final requestData = <String, dynamic>{
        'product_id': productId,
        'quantity': quantity,
      };

      // Include variant_id if provided and non-empty
      if (variantId != null && variantId.isNotEmpty) {
        requestData['variant_id'] = variantId;
      }

      // Perform JSON POST request
      final response = await dio.post(
        url,
        data: requestData,
        options: Options(
          headers: {'Content-Type': 'application/json'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        // Handle wrapped or direct response data
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data.containsKey('data') && data['data'] is Map) {
            return CartItemModel.fromJson(data['data'] as Map<String, dynamic>);
          }
          return CartItemModel.fromJson(data);
        }

        throw ServerException(message: 'Invalid response format');
      } else {
        final errorMessage = response.data?.toString() ?? 'Unknown error';
        throw ServerException(
          message:
              'Failed to add to cart (${response.statusCode}): $errorMessage',
        );
      }
    } on DioException catch (e) {
      // Extract and throw detailed error message
      String errorMessage = 'Failed to add to cart';
      if (e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map<String, dynamic>) {
          errorMessage =
              data['message']?.toString() ??
              data['error']?.toString() ??
              errorMessage;
        } else {
          errorMessage = data.toString();
        }
      } else if (e.message != null) {
        errorMessage = e.message!;
      }

      throw ServerException(message: errorMessage);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Error adding to cart: $e');
    }
  }

  @override
  Future<CartItemModel> updateCartItem(
    String userId,
    String itemId,
    int quantity,
  ) async {
    try {
      // Validate input parameters
      if (itemId.isEmpty) {
        throw ServerException(message: 'Item ID cannot be empty');
      }

      if (quantity < 1) {
        throw ServerException(message: 'Quantity must be at least 1');
      }

      final url = '${ApiConstants.baseUrl}${ApiConstants.cart}/$itemId';

      final requestData = {'quantity': quantity};

      // Perform JSON PUT request
      final response = await dio.put(
        url,
        data: requestData,
        options: Options(
          headers: {'Content-Type': 'application/json'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        // Handle wrapped or direct response data
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data.containsKey('data') && data['data'] is Map) {
            return CartItemModel.fromJson(data['data'] as Map<String, dynamic>);
          }
          return CartItemModel.fromJson(data);
        }

        throw ServerException(message: 'Invalid response format');
      } else {
        final errorMessage = response.data?.toString() ?? 'Unknown error';
        throw ServerException(
          message:
              'Failed to update cart item (${response.statusCode}): $errorMessage',
        );
      }
    } on DioException catch (e) {
      // Extract and throw detailed error message
      String errorMessage = 'Failed to update cart';
      if (e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map<String, dynamic>) {
          errorMessage =
              data['message']?.toString() ??
              data['error']?.toString() ??
              errorMessage;
        } else {
          errorMessage = data.toString();
        }
      } else if (e.message != null) {
        errorMessage = e.message!;
      }

      throw ServerException(message: errorMessage);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: 'Error updating cart item: $e');
    }
  }

  @override
  Future<bool> removeCartItem(String userId, String itemId) async {
    try {
      // Validate input parameter
      if (itemId.isEmpty) {
        throw ServerException(message: 'Item ID cannot be empty');
      }

      final url = '${ApiConstants.baseUrl}${ApiConstants.cart}/$itemId';

      // Perform DELETE request
      final response = await dio.delete(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        return false;
      }
    } on DioException catch (e) {
      // Treat 404 as success (item already removed)
      if (e.response?.statusCode == 404) {
        return true;
      }

      throw ServerException(message: 'Error removing from cart: ${e.message}');
    } catch (e) {
      throw ServerException(message: 'Error removing from cart: $e');
    }
  }

  @override
  Future<bool> clearCart(String userId) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.cart}';

      // Perform DELETE request
      final response = await dio.delete(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        return false;
      }
    } on DioException catch (e) {
      // Treat 404 as success (cart already empty)
      if (e.response?.statusCode == 404) {
        return true;
      }

      throw ServerException(message: 'Error clearing cart: ${e.message}');
    } catch (e) {
      throw ServerException(message: 'Error clearing cart: $e');
    }
  }

  /// Extracts response data, handling both wrapped and direct JSON formats.
  Map<String, dynamic> _extractResponseData(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      // Handle wrapped data
      if (responseData.containsKey('data') && responseData['data'] is Map) {
        return responseData['data'] as Map<String, dynamic>;
      }
      return responseData;
    }
    throw ServerException(message: 'Invalid response format');
  }

  /// Extracts error message from DioException, falling back to a default message.
  String _extractErrorMessage(DioException e, String defaultMessage) {
    if (e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic>) {
        return data['message']?.toString() ??
            data['error']?.toString() ??
            defaultMessage;
      }
      return data.toString();
    }
    return e.message ?? defaultMessage;
  }
}
