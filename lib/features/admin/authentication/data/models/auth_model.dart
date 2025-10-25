import '../../domain/entities/auth_entity.dart';
import '../../../users/data/models/user_model.dart';
import '../../../users/domain/entities/user_entity.dart';

/// Data model for authentication, extending [AuthEntity] to provide serialization capabilities.
class AuthModel extends AuthEntity {
  /// Constructs an [AuthModel] with required and optional authentication fields.
  const AuthModel({
    required super.user,
    super.token,
    super.refreshToken,
    super.tokenExpiry,
  });

  /// Creates an [AuthModel] instance from a JSON map.
  factory AuthModel.fromJson(Map<String, dynamic> json) {
    /// Extracts user data and deserializes it into a [UserModel].
    final UserModel user = UserModel.fromJson(json);

    return AuthModel(
      user: user,
      token: json['token'],
      refreshToken: json['refresh_token'],
      tokenExpiry: json['token_expiry'] != null
          ? DateTime.parse(json['token_expiry'])
          : null,
    );
  }

  /// Converts the [AuthModel] instance to a JSON map.
  Map<String, dynamic> toJson() {
    /// Serializes the user data from [UserModel].
    final userJson = (user as UserModel).toJson();

    return {
      ...userJson, // Spreads all user fields into the JSON map
      'token': token,
      'refresh_token': refreshToken,
      'token_expiry': tokenExpiry?.toIso8601String(),
    };
  }
}