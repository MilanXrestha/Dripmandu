import '../../../../../generated/protos/common.pb.dart';
import '../../domain/entities/address_entity.dart';

class AddressModel extends AddressEntity {
  final Address? protoAddress;

  const AddressModel({
    required super.id,
    required super.userId,
    required super.fullName,
    required super.phoneNumber,
    required super.addressLine1,
    super.addressLine2,
    required super.city,
    required super.state,
    required super.postalCode,
    required super.country,
    super.isDefault = false,
    this.protoAddress,
  });

  factory AddressModel.fromProto(Address pb) {
    return AddressModel(
      id: pb.id,
      userId: pb.userId,
      fullName: pb.fullName,
      phoneNumber: pb.phoneNumber,
      addressLine1: pb.addressLine1,
      addressLine2: pb.addressLine2,
      city: pb.city,
      state: pb.state,
      postalCode: pb.postalCode,
      country: pb.country,
      isDefault: pb.isDefault,
      protoAddress: pb,
    );
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      addressLine1: json['address_line1'] ?? '',
      addressLine2: json['address_line2'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      postalCode: json['postal_code'] ?? '',
      country: json['country'] ?? '',
      isDefault: json['is_default'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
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
  }

  Address toProto() {
    if (protoAddress != null) return protoAddress!;

    final pb = Address();
    pb.id = id;
    pb.userId = userId;
    pb.fullName = fullName;
    pb.phoneNumber = phoneNumber;
    pb.addressLine1 = addressLine1;
    pb.addressLine2 = addressLine2;
    pb.city = city;
    pb.state = state;
    pb.postalCode = postalCode;
    pb.country = country;
    pb.isDefault = isDefault;

    return pb;
  }

  factory AddressModel.fromEntity(AddressEntity entity) {
    return AddressModel(
      id: entity.id,
      userId: entity.userId,
      fullName: entity.fullName,
      phoneNumber: entity.phoneNumber,
      addressLine1: entity.addressLine1,
      addressLine2: entity.addressLine2,
      city: entity.city,
      state: entity.state,
      postalCode: entity.postalCode,
      country: entity.country,
      isDefault: entity.isDefault,
    );
  }
}