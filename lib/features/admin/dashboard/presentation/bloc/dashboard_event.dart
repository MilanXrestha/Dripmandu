import 'package:equatable/equatable.dart';
import '../../domain/entities/dashboard_entity.dart';

abstract class DashboardEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Event to load dashboard data for the first time
class LoadDashboardEvent extends DashboardEvent {}

/// Event to refresh dashboard data
class RefreshDashboardEvent extends DashboardEvent {}

/// Event to manually set dashboard data from external source
class SetDashboardDataEvent extends DashboardEvent {
  final DashboardEntity dashboardData;

  SetDashboardDataEvent(this.dashboardData);

  @override
  List<Object> get props => [dashboardData];
}