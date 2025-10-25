import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../models/dashboard_model.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardModel> getDashboardData();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final Dio dio;

  DashboardRemoteDataSourceImpl({required this.dio});

  @override
  Future<DashboardModel> getDashboardData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      if (token == null) {
        throw ServerException(message: 'Authentication token not found');
      }

      dio.options.headers['Authorization'] = 'Bearer $token';
      dio.options.headers['Content-Type'] = 'application/json';

      final statsResponse = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.dashboardStats}',
      );

      if (statsResponse.statusCode != 200) {
        throw ServerException(
          message:
              'Failed to fetch dashboard data, status: ${statsResponse.statusCode}',
        );
      }

      return DashboardModel.fromJson(statsResponse.data);
    } on DioException catch (e) {
      throw ServerException(message: 'Network error: ${e.message}');
    } catch (e) {
      throw ServerException(message: 'Error fetching dashboard data: $e');
    }
  }
}
