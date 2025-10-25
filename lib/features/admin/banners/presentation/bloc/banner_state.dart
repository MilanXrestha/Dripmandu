import 'package:equatable/equatable.dart';
import '../../domain/entities/banner_entity.dart';

/// Types of banner operations.
enum BannerOperation { create, update, delete, none }

/// Base class for all banner states.
abstract class BannerState extends Equatable {
  const BannerState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any banner operations.
class BannerInitial extends BannerState {}

/// Loading state while fetching banners.
class BannerLoading extends BannerState {}

/// State with successfully loaded banners list.
class BannersLoaded extends BannerState {
  final List<BannerEntity> banners;

  const BannersLoaded({required this.banners});

  @override
  List<Object?> get props => [banners];
}

/// State with a single loaded banner.
class BannerLoaded extends BannerState {
  final BannerEntity banner;

  const BannerLoaded({required this.banner});

  @override
  List<Object?> get props => [banner];
}

/// Loading state during create, update, or delete operations.
class BannerOperationLoading extends BannerState {
  final BannerOperation operation;
  final List<BannerEntity> currentBanners;

  const BannerOperationLoading({
    required this.operation,
    required this.currentBanners,
  });

  @override
  List<Object?> get props => [operation, currentBanners];
}

/// Success state after a banner operation completes.
class BannerOperationSuccess extends BannerState {
  final String message;
  final BannerOperation operation;

  const BannerOperationSuccess({
    required this.message,
    this.operation = BannerOperation.none,
  });

  @override
  List<Object?> get props => [message, operation];
}

/// Error state with failure message.
class BannerError extends BannerState {
  final String message;

  const BannerError({required this.message});

  @override
  List<Object?> get props => [message];
}
