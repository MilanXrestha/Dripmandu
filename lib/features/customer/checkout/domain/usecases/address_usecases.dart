import '../../../authentication/data/models/user_model.dart';
import '../repositories/checkout_repository.dart';

class AddressUseCases {
  final CheckoutRepository repository;

  AddressUseCases(this.repository);

  Future<List<AddressModel>> getAddresses() async {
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
    double? latitude,   // NEW
    double? longitude,  // NEW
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
      latitude: latitude,   // NEW
      longitude: longitude, // NEW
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
    double? latitude,   // NEW
    double? longitude,  // NEW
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
      latitude: latitude,   // NEW
      longitude: longitude, // NEW
    );
  }

  Future<bool> deleteAddress(String addressId) async {
    return await repository.deleteAddress(addressId);
  }

  Future<AddressModel> setDefaultAddress(String addressId) async {
    return await repository.setDefaultAddress(addressId);
  }
}