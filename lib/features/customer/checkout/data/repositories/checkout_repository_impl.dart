import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../../../admin/orders/domain/entities/order_entity.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/checkout_remote_datasource.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  final CheckoutRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  CheckoutRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<OrderEntity> createOrder({
    required String shippingAddressId,
    required String paymentMethod,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final order = await remoteDataSource.createOrder(
          shippingAddressId: shippingAddressId,
          paymentMethod: paymentMethod,
        );
        return order;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<OrderEntity> updateOrderPayment({
    required String orderId,
    required String transactionId,
    required String providerResponse,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final order = await remoteDataSource.updateOrderPayment(
          orderId: orderId,
          transactionId: transactionId,
          providerResponse: providerResponse,
        );
        return order;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<List<AddressModel>> getUserAddresses() async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.getUserAddresses();
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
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
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.addAddress(
          fullName: fullName,
          phoneNumber: phoneNumber,
          addressLine1: addressLine1,
          addressLine2: addressLine2,
          city: city,
          state: state,
          postalCode: postalCode,
          country: country,
          isDefault: isDefault,
          latitude: latitude,   // NEW
          longitude: longitude, // NEW
        );
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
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
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.updateAddress(
          addressId: addressId,
          fullName: fullName,
          phoneNumber: phoneNumber,
          addressLine1: addressLine1,
          addressLine2: addressLine2,
          city: city,
          state: state,
          postalCode: postalCode,
          country: country,
          isDefault: isDefault,
          latitude: latitude,   // NEW
          longitude: longitude, // NEW
        );
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<bool> deleteAddress(String addressId) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.deleteAddress(addressId);
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<AddressModel> setDefaultAddress(String addressId) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.setDefaultAddress(addressId);
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }
}