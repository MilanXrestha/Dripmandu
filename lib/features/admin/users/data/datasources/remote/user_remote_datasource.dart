import 'package:dio/dio.dart';
import 'package:quick_cart/core/constants/app_constants.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/user_model.dart';
import 'dart:io';
import '../../../../../../../generated/protos/user.pb.dart';

abstract class UserRemoteDataSource {
  Future<List<UserModel>> getUsers();
  Future<UserModel> getUserById(String id);
  Future<UserModel> updateUserRole(String id, String role);
  Future<bool> deleteUser(String id);
  Future<UserModel> updateProfilePhoto(String userId, String imagePath);
  Future<UserModel> updateUserProfile(String userId, {
    String? fullName,
    String? email,
    String? phone,
  });
  Future<bool> updateUserPassword(String userId, String currentPassword, String newPassword);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  UserRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<List<UserModel>> getUsers() async {
    try {
      // First try with Protocol Buffers
      if (dio.options.headers['Accept']?.contains('application/x-protobuf') == true) {
        try {
          final response = await _protoClient.getProto<UserListResponse>(
            '${ApiConstants.baseUrl}${ApiConstants.users}',
            UserListResponse.fromBuffer,
          );

          return response.message.users
              .map((user) => UserModel.fromProto(user))
              .toList();
        } catch (protoError) {
          
          // Fall back to JSON
        }
      }

      // JSON fallback
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.users}',
      );

      if (response.statusCode == 200) {
        List<dynamic> usersList;

        if (response.data is List) {
          usersList = response.data;
        } else if (response.data is Map) {
          if (response.data.containsKey('users')) {
            usersList = response.data['users'];
          } else {
            return [UserModel.fromJson(response.data)];
          }
        } else {
          return [];
        }

        return usersList.map((json) => UserModel.fromJson(json)).toList();
      } else {
        throw ServerException(message: 'Failed to fetch users');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to fetch users');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> getUserById(String id) async {
    try {
      // First try with Protocol Buffers
      if (dio.options.headers['Accept']?.contains('application/x-protobuf') == true) {
        try {
          final response = await _protoClient.getProto<User>(
            '${ApiConstants.baseUrl}${ApiConstants.users}/$id',
            User.fromBuffer,
          );

          return UserModel.fromProto(response.message);
        } catch (protoError) {
          
          // Fall back to JSON
        }
      }

      // JSON fallback
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.users}/$id',
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to fetch user');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to fetch user');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> updateUserRole(String id, String role) async {
    try {
      final response = await dio.patch(
        '${ApiConstants.baseUrl}${ApiConstants.users}/$id/role',
        data: {'user_role': role},
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to update user role');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to update user role');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> deleteUser(String id) async {
    try {
      final response = await dio.delete(
        '${ApiConstants.baseUrl}${ApiConstants.users}/$id',
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw ServerException(message: 'Failed to delete user');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to delete user');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> updateProfilePhoto(String userId, String imagePath) async {
    try {
      // First upload to Cloudinary
      final cloudinaryUrl = await _uploadToCloudinary(imagePath);

      // Then update user record
      final response = await dio.patch(
        '${ApiConstants.baseUrl}${ApiConstants.users}/$userId',
        data: {'photo_url': cloudinaryUrl},
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to update profile photo');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to update profile photo');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> updateUserProfile(String userId, {
    String? fullName,
    String? email,
    String? phone,
  }) async {
    try {
      // Prepare data payload - only include fields that are provided
      final Map<String, dynamic> data = {};
      if (fullName != null) data['full_name'] = fullName;
      if (email != null) data['email'] = email;
      if (phone != null) data['phone'] = phone;

      final response = await dio.patch(
        '${ApiConstants.baseUrl}${ApiConstants.users}/$userId',
        data: data,
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to update user profile');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to update user profile');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> updateUserPassword(String userId, String currentPassword, String newPassword) async {
    try {
      final response = await dio.patch(
        '${ApiConstants.baseUrl}${ApiConstants.users}/$userId/password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw ServerException(message: 'Failed to update password');
      }
    } on DioException catch (e) {
      // Check for 401 which likely means wrong current password
      if (e.response?.statusCode == 401) {
        throw ServerException(message: 'Current password is incorrect');
      }
      throw ServerException(message: e.message ?? 'Failed to update password');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  Future<String> _uploadToCloudinary(String imagePath) async {
    try {
      final file = File(imagePath);
      final fileName = imagePath.split('/').last;

      // Create form data for Cloudinary upload
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        ),
        'upload_preset': AppConstants.cloudinaryUploadPreset,
        'folder': 'profile',
      });

      // Upload to Cloudinary
      final cloudinaryDio = Dio(); // Create new Dio instance to avoid middlewares
      final response = await cloudinaryDio.post(
        'https://api.cloudinary.com/v1_1/${AppConstants.cloudinaryCloudName}/image/upload',
        data: formData,
      );

      if (response.statusCode == 200) {
        return response.data['secure_url'];
      } else {
        throw ServerException(message: 'Failed to upload image to Cloudinary');
      }
    } catch (e) {
      throw ServerException(message: 'Failed to upload image: ${e.toString()}');
    }
  }
}