import '../entities/report_entity.dart';

abstract class ReportRepository {
  Future<ReportEntity> getReports({
    String? startDate,
    String? endDate,
    String? period,
  });
}