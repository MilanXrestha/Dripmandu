import 'package:equatable/equatable.dart';
import 'address_entity.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String phone;
  final bool isAdmin;
  final String fcmToken;
  final String userRole;
  final String createdAt;
  final String updatedAt;
  final String photoUrl; // New field
  final List<AddressEntity> addresses;

  const UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    this.isAdmin = false,
    this.fcmToken = '',
    this.userRole = 'user',
    this.createdAt = '',
    this.updatedAt = '',
    this.photoUrl = '', // Default empty string
    this.addresses = const [],
  });

  // Factory constructor for creating an empty instance
  factory UserEntity.empty() =>
      const UserEntity(id: '', email: '', fullName: '', phone: '');

  // Method to create a copy with modified fields
  UserEntity copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    bool? isAdmin,
    String? fcmToken,
    String? userRole,
    String? createdAt,
    String? updatedAt,
    String? photoUrl,
    List<AddressEntity>? addresses,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      isAdmin: isAdmin ?? this.isAdmin,
      fcmToken: fcmToken ?? this.fcmToken,
      userRole: userRole ?? this.userRole,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      photoUrl: photoUrl ?? this.photoUrl,
      addresses: addresses ?? this.addresses,
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    fullName,
    phone,
    isAdmin,
    fcmToken,
    userRole,
    createdAt,
    updatedAt,
    photoUrl,
    addresses,
  ];
}