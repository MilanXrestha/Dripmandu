import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String? email;
  final String? fullName;
  final String? phone;
  final String? fcmToken;
  final String? userRole;
  final String? photoUrl;
  final String? createdAt;
  final String? updatedAt;
  final List<Address> addresses;
  final String? firebaseUid;

  const User({
    required this.id,
    this.email,
    this.fullName,
    this.phone,
    this.fcmToken,
    this.userRole = 'user',
    this.photoUrl,
    this.createdAt,
    this.updatedAt,
    this.addresses = const [],
    this.firebaseUid,
  });

  bool get isAdmin => userRole == 'admin';

  Address? get defaultAddress => addresses.where((a) => a.isDefault).firstOrNull;

  bool get hasAddress => addresses.isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    email,
    fullName,
    phone,
    fcmToken,
    userRole,
    photoUrl,
    createdAt,
    updatedAt,
    addresses,
    firebaseUid,
  ];
}

// UPDATED Address Entity with coordinates
class Address extends Equatable {
  final String id;
  final String userId;
  final String fullName;
  final String phoneNumber;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;
  final String? createdAt;
  final String? updatedAt;

  // NEW - Location coordinates
  final double? latitude;
  final double? longitude;

  const Address({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.phoneNumber,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.isDefault = false,
    this.createdAt,
    this.updatedAt,
    this.latitude,  // NEW
    this.longitude, // NEW
  });

  // Helper to check if address has valid coordinates
  bool get hasCoordinates => latitude != null && longitude != null;

  @override
  List<Object?> get props => [
    id,
    userId,
    fullName,
    phoneNumber,
    addressLine1,
    addressLine2,
    city,
    state,
    postalCode,
    country,
    isDefault,
    createdAt,
    updatedAt,
    latitude,  // NEW
    longitude, // NEW
  ];
}