import '../entities/dashboard_entity.dart';
import '../repositories/dashboard_repository.dart';

class DashboardUseCases {
  final DashboardRepository repository;

  DashboardUseCases(this.repository);

  Future<DashboardEntity> getDashboardData() async {
    return await repository.getDashboardData();
  }
}
