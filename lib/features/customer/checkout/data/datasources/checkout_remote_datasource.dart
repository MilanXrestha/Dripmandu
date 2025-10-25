import 'package:dio/dio.dart';
import '../../../../../core/constants/api_constants.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../admin/orders/data/models/order_model.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../../../../generated/protos/order.pb.dart';

abstract class CheckoutRemoteDataSource {
  Future<OrderModel> createOrder({
    required String shippingAddressId,
    required String paymentMethod,
  });

  Future<OrderModel> updateOrderPayment({
    required String orderId,
    required String transactionId,
    required String providerResponse,
  });

  Future<List<AddressModel>> getUserAddresses();

  Future<AddressModel> addAddress({
    required String fullName,
    required String phoneNumber,
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String state,
    required String postalCode,
    required String country,
    bool isDefault = false,
    double? latitude,   // NEW
    double? longitude,  // NEW
  });

  Future<AddressModel> updateAddress({
    required String addressId,
    required String fullName,
    required String phoneNumber,
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String state,
    required String postalCode,
    required String country,
    bool isDefault = false,
    double? latitude,   // NEW
    double? longitude,  // NEW
  });

  Future<bool> deleteAddress(String addressId);
  Future<AddressModel> setDefaultAddress(String addressId);
}

class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  final Dio dio;

  CheckoutRemoteDataSourceImpl({required this.dio});

  @override
  Future<OrderModel> createOrder({
    required String shippingAddressId,
    required String paymentMethod,
  }) async {
    try {
      
      
      

      final backendPaymentMethod = paymentMethod == 'cash_on_delivery' ? 'cod' : paymentMethod;

      final request = CreateOrderRequest();
      request.shippingAddressId = shippingAddressId;
      request.paymentMethod = backendPaymentMethod;

      final response = await dio.post(
        '${ApiConstants.baseUrl}/api/orders',
        data: request.writeToBuffer(),
        options: Options(
          headers: {
            'Content-Type': 'application/x-protobuf',
            'Accept': 'application/x-protobuf',
          },
          responseType: ResponseType.bytes,
        ),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        

        final order = Order.fromBuffer(response.data);
        return OrderModel.fromProto(order);
      } else {
        throw ServerException(message: 'Failed to create order');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to create order',
      );
    }
  }

  @override
  Future<OrderModel> updateOrderPayment({
    required String orderId,
    required String transactionId,
    required String providerResponse,
  }) async {
    try {
      
      
      

      final response = await dio.patch(
        '${ApiConstants.baseUrl}/api/orders/$orderId/payment',
        data: {
          'payment_status': 'paid',
          'transaction_id': transactionId,
          'provider_response': providerResponse,
        },
      );

      if (response.statusCode == 200) {
        
        return OrderModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to update order payment');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to update order payment',
      );
    }
  }

  @override
  Future<List<AddressModel>> getUserAddresses() async {
    try {
      

      final response = await dio.get(
        '${ApiConstants.baseUrl}/api/users/address',
      );

      if (response.statusCode == 200) {
        final List<dynamic> addressList = response.data is List
            ? response.data
            : (response.data['addresses'] ?? []);

        final addresses = addressList
            .map((json) => AddressModel.fromJson(json))
            .toList();

        
        return addresses;
      } else {
        throw ServerException(message: 'Failed to fetch addresses');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to fetch addresses',
      );
    }
  }

  @override
  Future<AddressModel> addAddress({
    required String fullName,
    required String phoneNumber,
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String state,
    required String postalCode,
    required String country,
    bool isDefault = false,
    double? latitude,   // NEW
    double? longitude,  // NEW
  }) async {
    try {
      

      final data = {
        'full_name': fullName,
        'phone_number': phoneNumber,
        'address_line1': addressLine1,
        'address_line2': addressLine2,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        'country': country,
        'is_default': isDefault,
      };

      // NEW - Only add coordinates if they exist
      if (latitude != null) {
        data['latitude'] = latitude;
      }
      if (longitude != null) {
        data['longitude'] = longitude;
      }

      final response = await dio.post(
        '${ApiConstants.baseUrl}/api/users/address',
        data: data,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        
        return AddressModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to add address');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to add address',
      );
    }
  }

  @override
  Future<AddressModel> updateAddress({
    required String addressId,
    required String fullName,
    required String phoneNumber,
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String state,
    required String postalCode,
    required String country,
    bool isDefault = false,
    double? latitude,   // NEW
    double? longitude,  // NEW
  }) async {
    try {
      

      final data = {
        'full_name': fullName,
        'phone_number': phoneNumber,
        'address_line1': addressLine1,
        'address_line2': addressLine2,
        'city': city,
        'state': state,
        'postal_code': postalCode,
        'country': country,
        'is_default': isDefault,
      };

      // NEW - Only add coordinates if they exist
      if (latitude != null) {
        data['latitude'] = latitude;
      }
      if (longitude != null) {
        data['longitude'] = longitude;
      }

      final response = await dio.put(
        '${ApiConstants.baseUrl}/api/users/address/$addressId',
        data: data,
      );

      if (response.statusCode == 200) {
        
        return AddressModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to update address');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to update address',
      );
    }
  }

  @override
  Future<bool> deleteAddress(String addressId) async {
    try {
      

      final response = await dio.delete(
        '${ApiConstants.baseUrl}/api/users/address/$addressId',
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        
        return true;
      } else {
        throw ServerException(message: 'Failed to delete address');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to delete address',
      );
    }
  }

  @override
  Future<AddressModel> setDefaultAddress(String addressId) async {
    try {
      

      final response = await dio.patch(
        '${ApiConstants.baseUrl}/api/users/address/$addressId/default',
      );

      if (response.statusCode == 200) {
        
        return AddressModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to set default address');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to set default address',
      );
    }
  }
}