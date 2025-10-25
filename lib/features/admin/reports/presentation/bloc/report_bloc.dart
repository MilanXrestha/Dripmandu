import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/report_entity.dart';
import '../../domain/usecases/report_usecases.dart';

abstract class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object?> get props => [];
}

class LoadReportsEvent extends ReportEvent {
  final String? startDate;
  final String? endDate;
  final String? period;

  const LoadReportsEvent({
    this.startDate,
    this.endDate,
    this.period,
  });

  @override
  List<Object?> get props => [startDate, endDate, period];
}

class ChangeReportPeriodEvent extends ReportEvent {
  final String period;

  const ChangeReportPeriodEvent({required this.period});

  @override
  List<Object> get props => [period];
}

class ChangeCustomDateRangeEvent extends ReportEvent {
  final String startDate;
  final String endDate;

  const ChangeCustomDateRangeEvent({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object> get props => [startDate, endDate];
}

class SetReportEvent extends ReportEvent {
  final ReportEntity report;
  final String currentPeriod;
  final String? startDate;
  final String? endDate;

  const SetReportEvent({
    required this.report,
    required this.currentPeriod,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [report, currentPeriod, startDate, endDate];
}

abstract class ReportState extends Equatable {
  const ReportState();

  @override
  List<Object?> get props => [];
}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportLoaded extends ReportState {
  final ReportEntity report;
  final String currentPeriod;
  final String? startDate;
  final String? endDate;

  const ReportLoaded({
    required this.report,
    required this.currentPeriod,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [report, currentPeriod, startDate, endDate];
}

class ReportError extends ReportState {
  final String message;

  const ReportError({required this.message});

  @override
  List<Object> get props => [message];
}

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportUseCases reportUseCases;
  ReportEntity? _cachedReport;
  String _cachedPeriod = 'week';
  String? _cachedStartDate;
  String? _cachedEndDate;

  ReportBloc({required this.reportUseCases}) : super(ReportInitial()) {
    on<LoadReportsEvent>(_onLoadReports);
    on<ChangeReportPeriodEvent>(_onChangePeriod);
    on<ChangeCustomDateRangeEvent>(_onChangeCustomDateRange);
    on<SetReportEvent>(_onSetReport);
  }

  Future<void> _onLoadReports(
      LoadReportsEvent event,
      Emitter<ReportState> emit,
      ) async {
    // Check if cached report matches requested period and dates
    if (_cachedReport != null &&
        _cachedPeriod == (event.period ?? 'week') &&
        _cachedStartDate == event.startDate &&
        _cachedEndDate == event.endDate) {
      emit(ReportLoaded(
        report: _cachedReport!,
        currentPeriod: _cachedPeriod,
        startDate: _cachedStartDate,
        endDate: _cachedEndDate,
      ));
      return;
    }

    emit(ReportLoading());
    try {
      final report = await reportUseCases.getReports(
        startDate: event.startDate,
        endDate: event.endDate,
        period: event.period,
      );
      _cachedReport = report;
      _cachedPeriod = event.period ?? 'week';
      _cachedStartDate = event.startDate;
      _cachedEndDate = event.endDate;
      emit(ReportLoaded(
        report: report,
        currentPeriod: _cachedPeriod,
        startDate: _cachedStartDate,
        endDate: _cachedEndDate,
      ));
    } catch (e) {
      
      emit(ReportError(message: e.toString()));
    }
  }

  Future<void> _onChangePeriod(
      ChangeReportPeriodEvent event,
      Emitter<ReportState> emit,
      ) async {
    // Check cache first
    if (_cachedReport != null &&
        _cachedPeriod == event.period &&
        _cachedStartDate == null &&
        _cachedEndDate == null) {
      emit(ReportLoaded(
        report: _cachedReport!,
        currentPeriod: event.period,
      ));
      return;
    }

    emit(ReportLoading());
    try {
      final report = await reportUseCases.getReports(
        period: event.period,
      );
      _cachedReport = report;
      _cachedPeriod = event.period;
      _cachedStartDate = null;
      _cachedEndDate = null;
      emit(ReportLoaded(
        report: report,
        currentPeriod: event.period,
      ));
    } catch (e) {
      
      emit(ReportError(message: e.toString()));
    }
  }

  Future<void> _onChangeCustomDateRange(
      ChangeCustomDateRangeEvent event,
      Emitter<ReportState> emit,
      ) async {
    emit(ReportLoading());
    try {
      final report = await reportUseCases.getReports(
        startDate: event.startDate,
        endDate: event.endDate,
        period: 'custom',
      );
      _cachedReport = report;
      _cachedPeriod = 'custom';
      _cachedStartDate = event.startDate;
      _cachedEndDate = event.endDate;
      emit(ReportLoaded(
        report: report,
        currentPeriod: 'custom',
        startDate: event.startDate,
        endDate: event.endDate,
      ));
    } catch (e) {
      
      emit(ReportError(message: e.toString()));
    }
  }

  void _onSetReport(
      SetReportEvent event,
      Emitter<ReportState> emit,
      ) {
    _cachedReport = event.report;
    _cachedPeriod = event.currentPeriod;
    _cachedStartDate = event.startDate;
    _cachedEndDate = event.endDate;
    emit(ReportLoaded(
      report: event.report,
      currentPeriod: event.currentPeriod,
      startDate: event.startDate,
      endDate: event.endDate,
    ));
  }
}