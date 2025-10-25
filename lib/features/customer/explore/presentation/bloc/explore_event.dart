import 'package:equatable/equatable.dart';

abstract class ExploreEvent extends Equatable {
  const ExploreEvent();

  @override
  List<Object?> get props => [];
}

class ExploreLoadedEvent extends ExploreEvent {
  const ExploreLoadedEvent();
}

class ExploreRefreshedEvent extends ExploreEvent {
  const ExploreRefreshedEvent();
}

class ExploreCategorySelectedEvent extends ExploreEvent {
  final String? categoryId;

  const ExploreCategorySelectedEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class ExploreSortChangedEvent extends ExploreEvent {
  final SortOption sortOption;

  const ExploreSortChangedEvent(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}

class ExploreSearchQueryChangedEvent extends ExploreEvent {
  final String query;

  const ExploreSearchQueryChangedEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ExploreProductTappedEvent extends ExploreEvent {
  final String productId;
  final String productName;

  const ExploreProductTappedEvent({
    required this.productId,
    required this.productName,
  });

  @override
  List<Object?> get props => [productId, productName];
}

// NEW: Pagination event
class ExploreLoadMoreEvent extends ExploreEvent {
  const ExploreLoadMoreEvent();
}

// Sort options
enum SortOption {
  nameAsc,
  nameDesc,
  priceAsc,
  priceDesc,
  newest,
  rating,
}