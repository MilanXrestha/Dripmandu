import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/usecases/review_usecases.dart';

abstract class ReviewEvent extends Equatable {
  const ReviewEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllReviewsEvent extends ReviewEvent {
  const LoadAllReviewsEvent();
}

class RefreshReviewsEvent extends ReviewEvent {
  const RefreshReviewsEvent();
}

class GetReviewEvent extends ReviewEvent {
  final String id;

  const GetReviewEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class GetProductReviewsEvent extends ReviewEvent {
  final String productId;

  const GetProductReviewsEvent({required this.productId});

  @override
  List<Object?> get props => [productId];
}

class DeleteReviewEvent extends ReviewEvent {
  final String id;

  const DeleteReviewEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class LoadReviewStatisticsEvent extends ReviewEvent {
  const LoadReviewStatisticsEvent();
}

class SetAllReviewsEvent extends ReviewEvent {
  final List<ReviewEntity> reviews;

  const SetAllReviewsEvent(this.reviews);

  @override
  List<Object?> get props => [reviews];
}

class SetReviewEvent extends ReviewEvent {
  final ReviewEntity review;

  const SetReviewEvent(this.review);

  @override
  List<Object?> get props => [review];
}

class SetReviewStatisticsEvent extends ReviewEvent {
  final ReviewStatisticsEntity statistics;

  const SetReviewStatisticsEvent(this.statistics);

  @override
  List<Object?> get props => [statistics];
}

enum ReviewOperation { delete, none }

abstract class ReviewState extends Equatable {
  const ReviewState();

  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {}

class ReviewLoading extends ReviewState {}

class AllReviewsLoaded extends ReviewState {
  final List<ReviewEntity> reviews;

  const AllReviewsLoaded({required this.reviews});

  @override
  List<Object?> get props => [reviews];
}

class ReviewLoaded extends ReviewState {
  final ReviewEntity review;

  const ReviewLoaded({required this.review});

  @override
  List<Object?> get props => [review];
}

class ProductReviewsLoaded extends ReviewState {
  final ProductReviewsEntity productReviews;

  const ProductReviewsLoaded({required this.productReviews});

  @override
  List<Object?> get props => [productReviews];
}

class ReviewStatisticsLoaded extends ReviewState {
  final ReviewStatisticsEntity statistics;

  const ReviewStatisticsLoaded({required this.statistics});

  @override
  List<Object?> get props => [statistics];
}

class ReviewOperationSuccess extends ReviewState {
  final String message;
  final ReviewOperation operation;

  const ReviewOperationSuccess({
    required this.message,
    this.operation = ReviewOperation.none,
  });

  @override
  List<Object?> get props => [message, operation];
}

class ReviewError extends ReviewState {
  final String message;

  const ReviewError({required this.message});

  @override
  List<Object?> get props => [message];
}

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final ReviewUseCases reviewUseCases;
  List<ReviewEntity>? _cachedReviews;
  ReviewStatisticsEntity? _cachedStatistics;

  ReviewBloc({required this.reviewUseCases}) : super(ReviewInitial()) {
    on<LoadAllReviewsEvent>(_onLoadAllReviews);
    on<RefreshReviewsEvent>(_onRefreshReviews);
    on<GetReviewEvent>(_onGetReview);
    on<GetProductReviewsEvent>(_onGetProductReviews);
    on<DeleteReviewEvent>(_onDeleteReview);
    on<LoadReviewStatisticsEvent>(_onLoadReviewStatistics);
    on<SetAllReviewsEvent>(_onSetAllReviews);
    on<SetReviewEvent>(_onSetReview);
    on<SetReviewStatisticsEvent>(_onSetReviewStatistics);
  }

  Future<void> _onLoadAllReviews(
      LoadAllReviewsEvent event,
      Emitter<ReviewState> emit,
      ) async {
    if (_cachedReviews != null) {
      emit(AllReviewsLoaded(reviews: _cachedReviews!));
      return;
    }

    emit(ReviewLoading());
    try {
      final reviews = await reviewUseCases.getAllReviews();
      _cachedReviews = reviews;
      emit(AllReviewsLoaded(reviews: reviews));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  Future<void> _onRefreshReviews(
      RefreshReviewsEvent event,
      Emitter<ReviewState> emit,
      ) async {
    emit(ReviewLoading());
    try {
      final reviews = await reviewUseCases.getAllReviews();
      _cachedReviews = reviews;
      emit(AllReviewsLoaded(reviews: reviews));
    } catch (e) {
      if (_cachedReviews != null) {
        emit(AllReviewsLoaded(reviews: _cachedReviews!));
      } else {
        emit(ReviewError(message: e.toString()));
      }
    }
  }

  Future<void> _onGetReview(
      GetReviewEvent event,
      Emitter<ReviewState> emit,
      ) async {
    emit(ReviewLoading());
    try {
      if (_cachedReviews != null) {
        final cachedReview = _cachedReviews!.firstWhere(
              (review) => review.id == event.id,
          orElse: () => ReviewEntity.empty(),
        );
        if (cachedReview.id.isNotEmpty) {
          emit(ReviewLoaded(review: cachedReview));
          return;
        }
      }
      final review = await reviewUseCases.getReviewById(event.id);
      emit(ReviewLoaded(review: review));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  Future<void> _onGetProductReviews(
      GetProductReviewsEvent event,
      Emitter<ReviewState> emit,
      ) async {
    emit(ReviewLoading());
    try {
      final productReviews = await reviewUseCases.getProductReviews(event.productId);
      emit(ProductReviewsLoaded(productReviews: productReviews));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  Future<void> _onDeleteReview(
      DeleteReviewEvent event,
      Emitter<ReviewState> emit,
      ) async {
    emit(ReviewLoading());
    try {
      final result = await reviewUseCases.deleteReview(event.id);
      if (result) {
        emit(const ReviewOperationSuccess(message: 'Review deleted successfully', operation: ReviewOperation.delete));
        final reviews = await reviewUseCases.getAllReviews();
        _cachedReviews = reviews;
        emit(AllReviewsLoaded(reviews: reviews));
      } else {
        emit(const ReviewError(message: 'Failed to delete review'));
      }
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  Future<void> _onLoadReviewStatistics(
      LoadReviewStatisticsEvent event,
      Emitter<ReviewState> emit,
      ) async {
    if (_cachedStatistics != null) {
      emit(ReviewStatisticsLoaded(statistics: _cachedStatistics!));
      return;
    }

    emit(ReviewLoading());
    try {
      final statistics = await reviewUseCases.getReviewStatistics();
      _cachedStatistics = statistics;
      emit(ReviewStatisticsLoaded(statistics: statistics));
    } catch (e) {
      emit(ReviewError(message: e.toString()));
    }
  }

  void _onSetAllReviews(
      SetAllReviewsEvent event,
      Emitter<ReviewState> emit,
      ) {
    _cachedReviews = event.reviews;
    emit(AllReviewsLoaded(reviews: event.reviews));
  }

  void _onSetReview(
      SetReviewEvent event,
      Emitter<ReviewState> emit,
      ) {
    emit(ReviewLoaded(review: event.review));
  }

  void _onSetReviewStatistics(
      SetReviewStatisticsEvent event,
      Emitter<ReviewState> emit,
      ) {
    _cachedStatistics = event.statistics;
    emit(ReviewStatisticsLoaded(statistics: event.statistics));
  }
}