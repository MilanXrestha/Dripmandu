import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/dashboard_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/local/dashboard_local_datasource.dart';
import '../datasources/remote/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource remoteDataSource;
  final DashboardLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  DashboardRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<DashboardEntity> getDashboardData() async {
    if (await networkInfo.isConnected) {
      try {
        final dashboardData = await remoteDataSource.getDashboardData();
        await localDataSource.cacheDashboardData(dashboardData);
        return dashboardData;
      } on ServerException catch (e) {
        final cachedData = await localDataSource.getCachedDashboardData();
        if (cachedData != null) {
          return cachedData;
        }
        throw Exception(e.message);
      }
    } else {
      final cachedData = await localDataSource.getCachedDashboardData();
      if (cachedData != null) {
        return cachedData;
      }
      throw Exception('No internet connection and no cached data available');
    }
  }
}