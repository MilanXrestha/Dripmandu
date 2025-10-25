import '../entities/report_entity.dart';
import '../repositories/report_repository.dart';

class ReportUseCases {
  final ReportRepository repository;

  ReportUseCases(this.repository);

  Future<ReportEntity> getReports({
    String? startDate,
    String? endDate,
    String? period,
  }) async {
    return await repository.getReports(
      startDate: startDate,
      endDate: endDate,
      period: period,
    );
  }
}