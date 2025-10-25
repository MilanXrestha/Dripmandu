import 'package:equatable/equatable.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../admin/categories/domain/entities/category_entity.dart';
import 'explore_event.dart';

enum ExploreStatus { initial, loading, loaded, error }

class ExploreState extends Equatable {
  final ExploreStatus status;
  final List<ProductEntity> allProducts;
  final List<ProductEntity> displayedProducts;
  final List<CategoryEntity> categories;
  final String? selectedCategoryId;
  final SortOption sortOption;
  final String searchQuery;
  final String errorMessage;
  final bool isRefreshing;
  final bool isLoadingMore; // NEW
  final bool hasMoreProducts; // NEW
  final int currentPage; // NEW
  final int itemsPerPage; // NEW

  const ExploreState({
    this.status = ExploreStatus.initial,
    this.allProducts = const [],
    this.displayedProducts = const [],
    this.categories = const [],
    this.selectedCategoryId,
    this.sortOption = SortOption.newest,
    this.searchQuery = '',
    this.errorMessage = '',
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.hasMoreProducts = true,
    this.currentPage = 1,
    this.itemsPerPage = 20,
  });

  ExploreState copyWith({
    ExploreStatus? status,
    List<ProductEntity>? allProducts,
    List<ProductEntity>? displayedProducts,
    List<CategoryEntity>? categories,
    String? selectedCategoryId,
    bool clearCategory = false,
    SortOption? sortOption,
    String? searchQuery,
    String? errorMessage,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? hasMoreProducts,
    int? currentPage,
    int? itemsPerPage,
  }) {
    return ExploreState(
      status: status ?? this.status,
      allProducts: allProducts ?? this.allProducts,
      displayedProducts: displayedProducts ?? this.displayedProducts,
      categories: categories ?? this.categories,
      selectedCategoryId: clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      sortOption: sortOption ?? this.sortOption,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMoreProducts: hasMoreProducts ?? this.hasMoreProducts,
      currentPage: currentPage ?? this.currentPage,
      itemsPerPage: itemsPerPage ?? this.itemsPerPage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    allProducts,
    displayedProducts,
    categories,
    selectedCategoryId,
    sortOption,
    searchQuery,
    errorMessage,
    isRefreshing,
    isLoadingMore,
    hasMoreProducts,
    currentPage,
    itemsPerPage,
  ];
}