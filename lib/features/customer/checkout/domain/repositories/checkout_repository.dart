import '../../../../admin/orders/domain/entities/order_entity.dart';
import '../../../authentication/data/models/user_model.dart';

abstract class CheckoutRepository {
  Future<OrderEntity> createOrder({
    required String shippingAddressId,
    required String paymentMethod,
  });

  Future<OrderEntity> updateOrderPayment({
    required String orderId,
    required String transactionId,
    required String providerResponse,
  });

  // USER ADDRESSES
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