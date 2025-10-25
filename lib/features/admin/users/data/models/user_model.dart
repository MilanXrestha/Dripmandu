import '../../../../../generated/protos/user.pb.dart';
import '../../domain/entities/address_entity.dart';
import '../../domain/entities/user_entity.dart';
import 'address_model.dart';

class UserModel extends UserEntity {
  final User? protoUser;

  const UserModel({
    required super.id,
    required super.email,
    required super.fullName,
    required super.phone,
    super.isAdmin = false,
    super.fcmToken = '',
    super.userRole = 'user',
    super.createdAt = '',
    super.updatedAt = '',
    super.photoUrl = '',
    super.addresses = const [],
    this.protoUser,
  });

  factory UserModel.fromProto(User pb) {
    List<AddressModel> addresses = [];
    for (var addr in pb.addresses) {
      addresses.add(AddressModel.fromProto(addr));
    }

    return UserModel(
      id: pb.id,
      email: pb.email,
      fullName: pb.fullName,
      phone: pb.phone,
      isAdmin: pb.isAdmin,
      fcmToken: pb.fcmToken,
      userRole: pb.userRole,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      photoUrl: pb.photoUrl,
      addresses: addresses,
      protoUser: pb,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    List<AddressModel> addresses = [];
    if (json['addresses'] != null && json['addresses'] is List) {
      addresses = (json['addresses'] as List)
          .map((address) => AddressModel.fromJson(address))
          .toList();
    }

    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      phone: json['phone'] ?? '',
      isAdmin: json['is_admin'] ?? false,
      fcmToken: json['fcm_token'] ?? '',
      userRole: json['user_role'] ?? 'user',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      photoUrl: json['photo_url'] ?? '',
      addresses: addresses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'is_admin': isAdmin,
      'fcm_token': fcmToken,
      'user_role': userRole,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'photo_url': photoUrl,
      'addresses': addresses.map((address) => (address as AddressModel).toJson()).toList(),
    };
  }

  User toProto() {
    if (protoUser != null) return protoUser!;

    final pb = User();
    pb.id = id;
    pb.email = email;
    pb.fullName = fullName;
    pb.phone = phone;
    pb.isAdmin = isAdmin;
    pb.fcmToken = fcmToken;
    pb.userRole = userRole;
    pb.createdAt = createdAt;
    pb.updatedAt = updatedAt;
    pb.photoUrl = photoUrl;

    // Add addresses
    for (final addr in addresses) {
      if (addr is AddressModel) {
        pb.addresses.add(addr.toProto());
      }
    }

    return pb;
  }

  factory UserModel.fromEntity(UserEntity entity) {
    List<AddressModel> addressModels = entity.addresses
        .map((addr) => addr is AddressModel ? addr : AddressModel.fromEntity(addr))
        .toList();

    return UserModel(
      id: entity.id,
      email: entity.email,
      fullName: entity.fullName,
      phone: entity.phone,
      isAdmin: entity.isAdmin,
      fcmToken: entity.fcmToken,
      userRole: entity.userRole,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      photoUrl: entity.photoUrl,
      addresses: addressModels,
    );
  }

  @override
  UserModel copyWith({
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
    return UserModel(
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
}