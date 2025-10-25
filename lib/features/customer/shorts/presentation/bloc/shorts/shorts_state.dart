import 'package:equatable/equatable.dart';
import '../../../domain/entities/short_entity.dart';

/// Shorts loading status enumeration
enum ShortsStatus {
  initial,
  loading,
  loaded,
  loadingMore,
  error,
}

/// Immutable state for shorts feed
class ShortsState extends Equatable {
  final ShortsStatus status;
  final List<CustomerShortEntity> shorts;
  final String? errorMessage;
  final bool hasReachedMax;
  final int currentPage;

  const ShortsState({
    this.status = ShortsStatus.initial,
    this.shorts = const [],
    this.errorMessage,
    this.hasReachedMax = false,
    this.currentPage = 0,
  });

  /// Creates copy with updated fields
  ShortsState copyWith({
    ShortsStatus? status,
    List<CustomerShortEntity>? shorts,
    String? errorMessage,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return ShortsState(
      status: status ?? this.status,
      shorts: shorts ?? this.shorts,
      errorMessage: errorMessage ?? this.errorMessage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    shorts,
    errorMessage,
    hasReachedMax,
    currentPage,
  ];
}