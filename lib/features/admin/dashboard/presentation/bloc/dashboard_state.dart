import 'package:equatable/equatable.dart';
import '../../domain/entities/dashboard_entity.dart';

enum DashboardStatus { initial, loading, loaded, error }

class DashboardState extends Equatable {
  final DashboardStatus status;
  final DashboardEntity? dashboardData;
  final String? errorMessage;
  final bool isInitialized;

  const DashboardState({
    this.status = DashboardStatus.initial,
    this.dashboardData,
    this.errorMessage,
    this.isInitialized = false,
  });

  DashboardState copyWith({
    DashboardStatus? status,
    DashboardEntity? dashboardData,
    String? errorMessage,
    bool? isInitialized,
  }) {
    return DashboardState(
      status: status ?? this.status,
      dashboardData: dashboardData ?? this.dashboardData,
      errorMessage: errorMessage,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }

  @override
  List<Object?> get props => [
    status,
    dashboardData,
    errorMessage,
    isInitialized,
  ];
}
