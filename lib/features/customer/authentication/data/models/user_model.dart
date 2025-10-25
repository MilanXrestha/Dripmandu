import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../../../generated/protos/common.pb.dart' as common_pb;
import '../../../../../generated/protos/user.pb.dart' as user_pb;
import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    super.email,
    super.fullName,
    super.phone,
    super.fcmToken,
    super.userRole = 'user',
    super.photoUrl,
    super.createdAt,
    super.updatedAt,
    super.addresses = const [],
    super.firebaseUid,
  });

  factory UserModel.fromFirebaseUser(firebase_auth.User user) {
    return UserModel(
      id: user.uid,
      email: user.email,
      fullName: user.displayName,
      phone: user.phoneNumber,
      photoUrl: user.photoURL,
      firebaseUid: user.uid,
      userRole: 'user',
    );
  }

  factory UserModel.fromProto(user_pb.User protoUser) {
    return UserModel(
      id: protoUser.id,
      email: protoUser.email,
      fullName: protoUser.fullName,
      phone: protoUser.phone,
      fcmToken: protoUser.fcmToken,
      userRole: protoUser.userRole,
      photoUrl: protoUser.photoUrl,
      createdAt: protoUser.createdAt,
      updatedAt: protoUser.updatedAt,
      addresses: protoUser.addresses
          .map((addr) => AddressModel.fromProto(addr))
          .toList(),
      firebaseUid: protoUser.firebaseUid,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    List<AddressModel> addresses = [];
    if (json['addresses'] != null && json['addresses'] is List) {
      addresses = (json['addresses'] as List)
          .map((addr) => AddressModel.fromJson(addr))
          .toList();
    }

    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email'],
      fullName: json['full_name'] ?? json['fullName'],
      phone: json['phone'],
      fcmToken: json['fcm_token'] ?? json['fcmToken'],
      userRole: json['user_role'] ?? json['userRole'] ?? 'user',
      photoUrl: json['photo_url'] ?? json['photoUrl'],
      createdAt: json['created_at'] ?? json['createdAt'],
      updatedAt: json['updated_at'] ?? json['updatedAt'],
      addresses: addresses,
      firebaseUid: json['firebase_uid'] ?? json['firebaseUid'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'fcm_token': fcmToken,
      'user_role': userRole,
      'photo_url': photoUrl,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'addresses': addresses
          .map((addr) => (addr as AddressModel).toJson())
          .toList(),
      'firebase_uid': firebaseUid,
    };
  }

  user_pb.User toProto() {
    final user = user_pb.User();
    user.id = id;
    user.email = email ?? '';
    user.fullName = fullName ?? '';
    user.phone = phone ?? '';
    user.fcmToken = fcmToken ?? '';
    user.userRole = userRole ?? 'user';
    user.isAdmin = userRole == 'admin';
    user.photoUrl = photoUrl ?? '';
    user.createdAt = createdAt ?? '';
    user.updatedAt = updatedAt ?? '';
    user.firebaseUid = firebaseUid ?? '';

    for (final address in addresses) {
      if (address is AddressModel) {
        user.addresses.add(address.toProto());
      }
    }

    return user;
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    String? fcmToken,
    String? userRole,
    String? photoUrl,
    String? createdAt,
    String? updatedAt,
    List<Address>? addresses,
    String? firebaseUid,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      fcmToken: fcmToken ?? this.fcmToken,
      userRole: userRole ?? this.userRole,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      addresses: addresses ?? this.addresses,
      firebaseUid: firebaseUid ?? this.firebaseUid,
    );
  }
}

// UPDATED AddressModel with coordinates
class AddressModel extends Address {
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
    super.createdAt,
    super.updatedAt,
    super.latitude,  // NEW
    super.longitude, // NEW
  });

  factory AddressModel.fromProto(common_pb.Address protoAddress) {
    return AddressModel(
      id: protoAddress.id,
      userId: protoAddress.userId,
      fullName: protoAddress.fullName,
      phoneNumber: protoAddress.phoneNumber,
      addressLine1: protoAddress.addressLine1,
      addressLine2: protoAddress.addressLine2.isNotEmpty ? protoAddress.addressLine2 : null,
      city: protoAddress.city,
      state: protoAddress.state,
      postalCode: protoAddress.postalCode,
      country: protoAddress.country,
      isDefault: protoAddress.isDefault,
      latitude: protoAddress.latitude != 0.0 ? protoAddress.latitude : null,   // NEW
      longitude: protoAddress.longitude != 0.0 ? protoAddress.longitude : null, // NEW
    );
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      addressLine1: json['address_line1'] ?? '',
      addressLine2: json['address_line2'],
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      postalCode: json['postal_code'] ?? '',
      country: json['country'] ?? 'Nepal',
      isDefault: json['is_default'] ?? false,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      latitude: json['latitude']?.toDouble(),   // NEW
      longitude: json['longitude']?.toDouble(), // NEW
    );
  }

  Map<String, dynamic> toJson() {
    final json = {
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
      'created_at': createdAt,
      'updated_at': updatedAt,
    };

    // NEW - Only include coordinates if they exist
    if (latitude != null) {
      json['latitude'] = latitude;
    }
    if (longitude != null) {
      json['longitude'] = longitude;
    }

    return json;
  }

  common_pb.Address toProto() {
    final address = common_pb.Address();
    address.id = id;
    address.userId = userId;
    address.fullName = fullName;
    address.phoneNumber = phoneNumber;
    address.addressLine1 = addressLine1;
    address.addressLine2 = addressLine2 ?? '';
    address.city = city;
    address.state = state;
    address.postalCode = postalCode;
    address.country = country;
    address.isDefault = isDefault;

    // NEW - Add coordinates
    address.latitude = latitude ?? 0.0;
    address.longitude = longitude ?? 0.0;

    return address;
  }

  String get displayAddress {
    final parts = <String>[];
    parts.add(addressLine1);
    if (addressLine2 != null && addressLine2!.isNotEmpty) {
      parts.add(addressLine2!);
    }
    parts.add(city);
    parts.add(state);
    parts.add(postalCode);
    parts.add(country);
    return parts.join(', ');
  }

  AddressModel copyWith({
    String? id,
    String? userId,
    String? fullName,
    String? phoneNumber,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? state,
    String? postalCode,
    String? country,
    bool? isDefault,
    String? createdAt,
    String? updatedAt,
    double? latitude,  // NEW
    double? longitude, // NEW
  }) {
    return AddressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      latitude: latitude ?? this.latitude,   // NEW
      longitude: longitude ?? this.longitude, // NEW
    );
  }
}