import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/dashboard_usecases.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardUseCases dashboardUseCases;

  DashboardBloc({required this.dashboardUseCases})
    : super(const DashboardState()) {
    on<LoadDashboardEvent>(_onLoadDashboard);
    on<RefreshDashboardEvent>(_onRefreshDashboard);
    on<SetDashboardDataEvent>(_onSetDashboardData);
  }

  /// Handles initial dashboard data loading
  Future<void> _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.isInitialized) {
      return;
    }

    emit(state.copyWith(status: DashboardStatus.loading));

    try {
      final dashboardData = await dashboardUseCases.getDashboardData();
      emit(
        state.copyWith(
          status: DashboardStatus.loaded,
          dashboardData: dashboardData,
          isInitialized: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DashboardStatus.error,
          errorMessage: e.toString(),
          isInitialized: true,
        ),
      );
    }
  }

  /// Handles dashboard data refresh while keeping current data visible
  Future<void> _onRefreshDashboard(
    RefreshDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(status: DashboardStatus.loading));

    try {
      final dashboardData = await dashboardUseCases.getDashboardData();
      emit(
        state.copyWith(
          status: DashboardStatus.loaded,
          dashboardData: dashboardData,
          isInitialized: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: DashboardStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  /// Handles manually setting dashboard data from AdminDataBloc
  void _onSetDashboardData(
    SetDashboardDataEvent event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        status: DashboardStatus.loaded,
        dashboardData: event.dashboardData,
        isInitialized: true,
      ),
    );
  }
}
