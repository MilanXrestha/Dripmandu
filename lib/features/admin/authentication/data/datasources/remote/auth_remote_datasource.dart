import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../models/auth_model.dart';

/// Abstract class defining the contract for remote authentication data source operations.
abstract class AuthRemoteDataSource {
  /// Performs a login operation with the provided email and password.
  Future<AuthModel> login(String email, String password);
}

/// Implementation of [AuthRemoteDataSource] using [Dio] for HTTP requests.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  /// Constructor requiring an initialized [Dio] instance.
  AuthRemoteDataSourceImpl({required this.dio});

  @override
  Future<AuthModel> login(String email, String password) async {
    try {
      /// Sends a POST request to the login endpoint with email and password.
      final response = await dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.login}',
        data: {
          'email': email,
          'password': password,
        },
      );

      /// Verifies if the response status code indicates success.
      if (response.statusCode == 200) {
        /// Deserializes the response data into an [AuthModel].
        final user = AuthModel.fromJson(response.data);

        /// Ensures the user has admin privileges based on the user_role field.
        if (user.userRole != 'admin') {
          throw ServerException(message: 'Not authorized as admin. Role: ${user.userRole}');
        }

        return user;
      } else {
        /// Throws an exception for non-200 status codes.
        throw ServerException(message: 'Login failed with status ${response.statusCode}');
      }
    } on DioException catch (e) {
      /// Extracts error message from the response or provides a default message.
      final errorMessage = e.response?.data?['message'] ?? 'Login failed';
      throw ServerException(message: 'Network error: $errorMessage');
    } catch (e) {
      /// Handles any unexpected errors during the login process.
      throw ServerException(message: 'Login error: ${e.toString()}');
    }
  }
}