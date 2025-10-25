import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/report_entity.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/local/report_local_datasource.dart';
import '../datasources/remote/report_remote_datasource.dart';

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDataSource remoteDataSource;
  final ReportLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ReportRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<ReportEntity> getReports({
    String? startDate,
    String? endDate,
    String? period,
  }) async {
    // Generate cache key for this specific request
    final cacheKey = localDataSource.generateCacheKey(
      startDate: startDate,
      endDate: endDate,
      period: period,
    );

    if (await networkInfo.isConnected) {
      try {
        final report = await remoteDataSource.getReports(
          startDate: startDate,
          endDate: endDate,
          period: period,
        );

        // Cache the data for offline access
        await localDataSource.cacheReport(report, cacheKey);

        return report;
      } on ServerException catch (e) {
        // Try to get cached data
        final cachedReport = await localDataSource.getCachedReport(cacheKey);
        if (cachedReport != null) {
          
          return cachedReport;
        }
        throw Exception(e.message);
      }
    } else {
      // No internet, get cached data
      final cachedReport = await localDataSource.getCachedReport(cacheKey);
      if (cachedReport != null) {
        
        return cachedReport;
      }
      throw Exception('No internet connection and no cached data available');
    }
  }
}