import '../../../../admin/orders/domain/entities/order_entity.dart';
import '../../../authentication/data/models/user_model.dart';
import '../repositories/checkout_repository.dart';

class CheckoutUseCases {
  final CheckoutRepository repository;

  CheckoutUseCases(this.repository);

  Future<OrderEntity> createOrder({
    required String shippingAddressId,
    required String paymentMethod,
  }) async {
    return await repository.createOrder(
      shippingAddressId: shippingAddressId,
      paymentMethod: paymentMethod,
    );
  }

  Future<OrderEntity> updateOrderPayment({
    required String orderId,
    required String transactionId,
    required String providerResponse,
  }) async {
    return await repository.updateOrderPayment(
      orderId: orderId,
      transactionId: transactionId,
      providerResponse: providerResponse,
    );
  }

  // USER ADDRESSES
  Future<List<AddressModel>> getUserAddresses() async {
    return await repository.getUserAddresses();
  }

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
  }) async {
    return await repository.addAddress(
      fullName: fullName,
      phoneNumber: phoneNumber,
      addressLine1: addressLine1,
      addressLine2: addressLine2,
      city: city,
      state: state,
      postalCode: postalCode,
      country: country,
      isDefault: isDefault,
    );
  }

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
  }) async {
    return await repository.updateAddress(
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
    );
  }

  Future<bool> deleteAddress(String addressId) async {
    return await repository.deleteAddress(addressId);
  }

  Future<AddressModel> setDefaultAddress(String addressId) async {
    return await repository.setDefaultAddress(addressId);
  }

}