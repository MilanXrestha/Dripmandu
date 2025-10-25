import 'package:equatable/equatable.dart';
import '../../../users/domain/entities/user_entity.dart';

/// Entity representing authentication data, extending [Equatable] for value comparison.
class AuthEntity extends Equatable {
  final UserEntity user;
  final String? token;
  final String? refreshToken;
  final DateTime? tokenExpiry;

  /// Constructs an [AuthEntity] with required user and optional authentication fields.
  const AuthEntity({
    required this.user,
    this.token,
    this.refreshToken,
    this.tokenExpiry,
  });

  /// Convenience getter for accessing the user's ID directly.
  String get id => user.id;

  /// Convenience getter for accessing the user's email directly.
  String get email => user.email;

  /// Convenience getter for accessing the user's full name directly.
  String get fullName => user.fullName;

  /// Convenience getter for accessing the user's phone number directly.
  String get phone => user.phone;

  /// Convenience getter for accessing the user's admin status directly.
  bool get isAdmin => user.isAdmin;

  /// Convenience getter for accessing the user's FCM token directly.
  String get fcmToken => user.fcmToken;

  /// Convenience getter for accessing the user's role directly.
  String get userRole => user.userRole;

  /// Convenience getter for accessing the user's creation timestamp directly.
  String get createdAt => user.createdAt;

  /// Convenience getter for accessing the user's update timestamp directly.
  String get updatedAt => user.updatedAt;

  /// Creates a copy of the [AuthEntity] with optional field updates.
  AuthEntity copyWith({
    UserEntity? user,
    String? token,
    String? refreshToken,
    DateTime? tokenExpiry,
  }) {
    return AuthEntity(
      user: user ?? this.user,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      tokenExpiry: tokenExpiry ?? this.tokenExpiry,
    );
  }

  /// Defines the properties used for value equality comparison.
  @override
  List<Object?> get props => [user, token, refreshToken, tokenExpiry];
}
