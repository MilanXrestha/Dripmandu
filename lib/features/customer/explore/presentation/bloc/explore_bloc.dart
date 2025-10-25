import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../admin/categories/domain/entities/category_entity.dart';
import '../../../home/domain/usecases/customer_product_usecases.dart';
import '../../../home/domain/usecases/customer_category_usecases.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_state.dart';
import 'explore_event.dart';
import 'explore_state.dart';

class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final CustomerProductUseCases productUseCases;
  final CustomerCategoryUseCases categoryUseCases;
  final CustomerDataBloc customerDataBloc;

  ExploreBloc({
    required this.productUseCases,
    required this.categoryUseCases,
    required this.customerDataBloc,
  }) : super(const ExploreState()) {
    on<ExploreLoadedEvent>(_onLoaded);
    on<ExploreRefreshedEvent>(_onRefreshed);
    on<ExploreCategorySelectedEvent>(_onCategorySelected);
    on<ExploreSortChangedEvent>(_onSortChanged);
    on<ExploreSearchQueryChangedEvent>(_onSearchQueryChanged);
    on<ExploreProductTappedEvent>(_onProductTapped);
    on<ExploreLoadMoreEvent>(_onLoadMore);
  }

  Future<void> _onLoaded(
      ExploreLoadedEvent event,
      Emitter<ExploreState> emit,
      ) async {
    emit(state.copyWith(status: ExploreStatus.loading));

    try {
      final customerState = customerDataBloc.state;

      if (customerState.status == CustomerDataStatus.loaded) {
        final categories = customerState.categories;
        final allProducts = await productUseCases.repository.getProducts(limit: 100);

        final filtered = _filterProducts(allProducts, null, '');
        final sorted = _sortProducts(filtered, state.sortOption);
        final paginated = _paginateProducts(sorted, 1, state.itemsPerPage);

        emit(state.copyWith(
          status: ExploreStatus.loaded,
          allProducts: sorted,
          displayedProducts: paginated,
          categories: categories,
          currentPage: 1,
          hasMoreProducts: sorted.length > state.itemsPerPage,
        ));
        return;
      }

      final List<CategoryEntity> categories = await categoryUseCases.getCategories();
      final List<ProductEntity> allProducts = await productUseCases.repository.getProducts(limit: 100);

      final filtered = _filterProducts(allProducts, null, '');
      final sorted = _sortProducts(filtered, state.sortOption);
      final paginated = _paginateProducts(sorted, 1, state.itemsPerPage);

      emit(state.copyWith(
        status: ExploreStatus.loaded,
        allProducts: sorted,
        displayedProducts: paginated,
        categories: categories,
        currentPage: 1,
        hasMoreProducts: sorted.length > state.itemsPerPage,
      ));
    } catch (e) {
      
      emit(state.copyWith(
        status: ExploreStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onRefreshed(
      ExploreRefreshedEvent event,
      Emitter<ExploreState> emit,
      ) async {
    emit(state.copyWith(isRefreshing: true));

    try {
      productUseCases.clearCache();

      final List<CategoryEntity> categories = await categoryUseCases.getCategories(forceRefresh: true);
      final List<ProductEntity> allProducts = await productUseCases.repository.getProducts(limit: 100);

      final filtered = _filterProducts(allProducts, state.selectedCategoryId, state.searchQuery);
      final sorted = _sortProducts(filtered, state.sortOption);
      final paginated = _paginateProducts(sorted, 1, state.itemsPerPage);

      emit(state.copyWith(
        status: ExploreStatus.loaded,
        allProducts: sorted,
        displayedProducts: paginated,
        categories: categories,
        isRefreshing: false,
        currentPage: 1,
        hasMoreProducts: sorted.length > state.itemsPerPage,
      ));
    } catch (e) {
      
      emit(state.copyWith(
        isRefreshing: false,
        status: ExploreStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onCategorySelected(
      ExploreCategorySelectedEvent event,
      Emitter<ExploreState> emit,
      ) {
    final filtered = _filterProducts(state.allProducts, event.categoryId, state.searchQuery);
    final sorted = _sortProducts(filtered, state.sortOption);
    final paginated = _paginateProducts(sorted, 1, state.itemsPerPage);

    emit(state.copyWith(
      selectedCategoryId: event.categoryId,
      displayedProducts: paginated,
      clearCategory: event.categoryId == null,
      currentPage: 1,
      hasMoreProducts: sorted.length > state.itemsPerPage,
    ));
  }

  void _onSortChanged(
      ExploreSortChangedEvent event,
      Emitter<ExploreState> emit,
      ) {
    final filtered = _filterProducts(state.allProducts, state.selectedCategoryId, state.searchQuery);
    final sorted = _sortProducts(filtered, event.sortOption);
    final paginated = _paginateProducts(sorted, 1, state.itemsPerPage);

    emit(state.copyWith(
      sortOption: event.sortOption,
      displayedProducts: paginated,
      currentPage: 1,
      hasMoreProducts: sorted.length > state.itemsPerPage,
    ));
  }

  void _onSearchQueryChanged(
      ExploreSearchQueryChangedEvent event,
      Emitter<ExploreState> emit,
      ) {
    final filtered = _filterProducts(state.allProducts, state.selectedCategoryId, event.query);
    final sorted = _sortProducts(filtered, state.sortOption);
    final paginated = _paginateProducts(sorted, 1, state.itemsPerPage);

    emit(state.copyWith(
      searchQuery: event.query,
      displayedProducts: paginated,
      currentPage: 1,
      hasMoreProducts: sorted.length > state.itemsPerPage,
    ));
  }

  void _onProductTapped(
      ExploreProductTappedEvent event,
      Emitter<ExploreState> emit,
      ) {
    
  }

  // NEW: Load more products (pagination)
  void _onLoadMore(
      ExploreLoadMoreEvent event,
      Emitter<ExploreState> emit,
      ) {
    if (!state.hasMoreProducts || state.isLoadingMore) return;

    emit(state.copyWith(isLoadingMore: true));

    final nextPage = state.currentPage + 1;
    final filtered = _filterProducts(state.allProducts, state.selectedCategoryId, state.searchQuery);
    final sorted = _sortProducts(filtered, state.sortOption);
    final newItems = _paginateProducts(sorted, nextPage, state.itemsPerPage);

    final allDisplayed = [...state.displayedProducts, ...newItems];

    emit(state.copyWith(
      displayedProducts: allDisplayed,
      currentPage: nextPage,
      hasMoreProducts: allDisplayed.length < sorted.length,
      isLoadingMore: false,
    ));

    
  }

  // Helper methods
  List<ProductEntity> _filterProducts(
      List<ProductEntity> products,
      String? categoryId,
      String query,
      ) {
    var filtered = products;

    if (categoryId != null && categoryId.isNotEmpty) {
      filtered = filtered.where((p) => p.categoryId == categoryId).toList();
    }

    if (query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      filtered = filtered.where((p) {
        return p.nameEn.toLowerCase().contains(q) ||
            p.nameNp.toLowerCase().contains(q) ||
            p.descriptionEn.toLowerCase().contains(q) ||
            p.descriptionNp.toLowerCase().contains(q) ||
            (p.categoryNameEn?.toLowerCase().contains(q) ?? false) ||
            (p.categoryNameNp?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    return filtered;
  }

  List<ProductEntity> _sortProducts(
      List<ProductEntity> products,
      SortOption option,
      ) {
    final sorted = List<ProductEntity>.from(products);

    switch (option) {
      case SortOption.nameAsc:
        sorted.sort((a, b) => a.nameEn.toLowerCase().compareTo(b.nameEn.toLowerCase()));
        break;
      case SortOption.nameDesc:
        sorted.sort((a, b) => b.nameEn.toLowerCase().compareTo(a.nameEn.toLowerCase()));
        break;
      case SortOption.priceAsc:
        sorted.sort((a, b) {
          final priceA = a.discountPrice ?? a.price;
          final priceB = b.discountPrice ?? b.price;
          return priceA.compareTo(priceB);
        });
        break;
      case SortOption.priceDesc:
        sorted.sort((a, b) {
          final priceA = a.discountPrice ?? a.price;
          final priceB = b.discountPrice ?? b.price;
          return priceB.compareTo(priceA);
        });
        break;
      case SortOption.newest:
        sorted.sort((a, b) {
          if (a.createdAt.isEmpty || b.createdAt.isEmpty) return 0;
          return b.createdAt.compareTo(a.createdAt);
        });
        break;
      case SortOption.rating:
        sorted.sort((a, b) {
          final ratingCompare = b.averageRating.compareTo(a.averageRating);
          if (ratingCompare != 0) return ratingCompare;
          return b.reviewCount.compareTo(a.reviewCount);
        });
        break;
    }

    return sorted;
  }

  // NEW: Pagination helper
  List<ProductEntity> _paginateProducts(
      List<ProductEntity> products,
      int page,
      int itemsPerPage,
      ) {
    final startIndex = (page - 1) * itemsPerPage;
    final endIndex = startIndex + itemsPerPage;

    if (startIndex >= products.length) return [];

    return products.sublist(
      startIndex,
      endIndex > products.length ? products.length : endIndex,
    );
  }
}