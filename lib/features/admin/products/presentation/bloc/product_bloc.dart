import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/product_usecases.dart';
import 'product_event.dart';
import 'product_state.dart';

/// BLoC responsible for managing product state throughout the application.
///
/// Handles operations like loading, filtering, searching, creating, updating,
/// and deleting products. Maintains a cached copy of products to optimize
/// performance and reduce API calls.
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductUseCases productUseCases;

  /// Cached products to avoid unnecessary API calls
  List<ProductEntity>? _cachedProducts;

  /// Maximum number of products to fetch (high enough for admin panel)
  static const int _maxProductLimit = 10000;

  ProductBloc({required this.productUseCases}) : super(ProductInitial()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<RefreshProductsEvent>(_onRefreshProducts);
    on<SearchProductsEvent>(_onSearchProducts);
    on<ClearSearchEvent>(_onClearSearch);
    on<GetProductEvent>(_onGetProduct);
    on<AddProductEvent>(_onAddProduct);
    on<UpdateProductEvent>(_onUpdateProduct);
    on<DeleteProductEvent>(_onDeleteProduct);
    on<FilterProductsByCategoryEvent>(_onFilterProductsByCategory);
    on<SetProductsEvent>(_onSetProducts);
  }

  /// Handles loading products from repository or cached data
  Future<void> _onLoadProducts(
      LoadProductsEvent event,
      Emitter<ProductState> emit,
      ) async {
    if (_cachedProducts != null && _cachedProducts!.isNotEmpty) {
      emit(ProductsLoaded(
        products: _cachedProducts!,
        filteredProducts: _cachedProducts!,
      ));
      return;
    }

    emit(const ProductLoading());
    try {
      final products = await productUseCases.getProducts(
        limit: _maxProductLimit,
      );
      _cachedProducts = products;
      emit(ProductsLoaded(
        products: products,
        filteredProducts: products,
      ));
    } catch (e) {
      emit(ProductError(message: e.toString()));
    }
  }

  /// Handles refreshing products from the API, discarding cache
  Future<void> _onRefreshProducts(
      RefreshProductsEvent event,
      Emitter<ProductState> emit,
      ) async {
    emit(ProductLoading(products: _cachedProducts));

    try {
      final products = await productUseCases.getProducts(
        limit: _maxProductLimit,
      );
      _cachedProducts = products;
      emit(ProductsLoaded(
        products: products,
        filteredProducts: products,
      ));
    } catch (e) {
      if (_cachedProducts != null && _cachedProducts!.isNotEmpty) {
        emit(ProductError(
          message: e.toString(),
          products: _cachedProducts,
        ));

        emit(ProductsLoaded(
          products: _cachedProducts!,
          filteredProducts: _cachedProducts!,
        ));
      } else {
        emit(ProductError(message: e.toString()));
      }
    }
  }

  /// Handles searching through products by query or applying filters
  void _onSearchProducts(
      SearchProductsEvent event,
      Emitter<ProductState> emit,
      ) {
    if (_cachedProducts == null || _cachedProducts!.isEmpty) {
      return;
    }

    final query = event.query.trim();

    // Handle special filter searches from dashboard
    if (query.startsWith('__FILTER__')) {
      final filterType = query.substring(10); // Remove '__FILTER__' prefix
      List<ProductEntity> filteredProducts = [];

      switch (filterType) {
        case 'top-rated':
          filteredProducts = _cachedProducts!.where((p) => p.isTopRated).toList();
          break;
        case 'featured':
          filteredProducts = _cachedProducts!.where((p) => p.isFeatured).toList();
          break;
        case 'low-stock':
          filteredProducts =
              _cachedProducts!.where((p) => p.stockQuantity <= 5).toList();
          break;
        case 'new-arrival':
          filteredProducts = _cachedProducts!.where((p) => p.isNewArrival).toList();
          break;
      }

      emit(ProductsLoaded(
        products: _cachedProducts!,
        filteredProducts: filteredProducts,
        searchQuery: query,
        isSearching: false,
      ));
      return;
    }

    // Normal text search handling
    if (query.isEmpty) {
      emit(ProductsLoaded(
        products: _cachedProducts!,
        filteredProducts: _cachedProducts!,
        searchQuery: '',
        isSearching: false,
      ));
      return;
    }

    final filteredProducts = _performSearch(_cachedProducts!, query);

    emit(ProductsLoaded(
      products: _cachedProducts!,
      filteredProducts: filteredProducts,
      searchQuery: query,
      isSearching: false,
    ));
  }

  /// Internal search logic for filtering products by query
  List<ProductEntity> _performSearch(List<ProductEntity> products, String query) {
    final searchTerm = query.toLowerCase().trim();
    if (searchTerm.isEmpty) return products;

    return products.where((product) {
      final englishName = product.nameEn.toLowerCase();
      final nepaliName = product.nameNp.toLowerCase();
      final englishDescription = product.descriptionEn.toLowerCase();
      final nepaliDescription = product.descriptionNp.toLowerCase();
      final categoryName = (product.categoryNameEn ?? '').toLowerCase();
      final categoryNameNp = (product.categoryNameNp ?? '').toLowerCase();

      return englishName.contains(searchTerm) ||
          nepaliName.contains(searchTerm) ||
          englishDescription.contains(searchTerm) ||
          nepaliDescription.contains(searchTerm) ||
          categoryName.contains(searchTerm) ||
          categoryNameNp.contains(searchTerm);
    }).toList();
  }

  /// Clears the current search and shows all products
  void _onClearSearch(
      ClearSearchEvent event,
      Emitter<ProductState> emit,
      ) {
    if (_cachedProducts != null) {
      emit(ProductsLoaded(
        products: _cachedProducts!,
        filteredProducts: _cachedProducts!,
        searchQuery: '',
        isSearching: false,
      ));
    }
  }

  /// Fetches a single product by its ID
  Future<void> _onGetProduct(
      GetProductEvent event,
      Emitter<ProductState> emit,
      ) async {
    emit(const ProductLoading());
    try {
      final product = await productUseCases.getProductById(event.id);
      emit(ProductLoaded(product: product));
    } catch (e) {
      emit(ProductError(message: e.toString()));
    }
  }

  /// Handles creating a new product
  Future<void> _onAddProduct(
      AddProductEvent event,
      Emitter<ProductState> emit,
      ) async {
    emit(const ProductLoading(operation: ProductOperation.create));

    try {
      final createdProduct = await productUseCases.createProduct(event.product);

      if (_cachedProducts != null) {
        _cachedProducts = [..._cachedProducts!, createdProduct];
      } else {
        _cachedProducts = [createdProduct];
      }

      emit(ProductOperationSuccess(
        message: 'Product created successfully',
        operation: ProductOperation.create,
        products: _cachedProducts!,
      ));

      emit(ProductsLoaded(
        products: _cachedProducts!,
        filteredProducts: _cachedProducts!,
      ));
    } catch (e) {
      emit(ProductError(
        message: e.toString(),
        products: _cachedProducts,
      ));

      if (_cachedProducts != null && _cachedProducts!.isNotEmpty) {
        emit(ProductsLoaded(
          products: _cachedProducts!,
          filteredProducts: _cachedProducts!,
        ));
      }
    }
  }

  /// Handles updating an existing product
  Future<void> _onUpdateProduct(
      UpdateProductEvent event,
      Emitter<ProductState> emit,
      ) async {
    emit(ProductLoading(
      operation: ProductOperation.update,
      products: _cachedProducts,
    ));

    try {
      final updatedProduct = await productUseCases.updateProduct(event.product);

      if (_cachedProducts != null) {
        final index =
        _cachedProducts!.indexWhere((prod) => prod.id == event.product.id);
        if (index != -1) {
          _cachedProducts![index] = updatedProduct;
        }
      }

      emit(ProductOperationSuccess(
        message: 'Product updated successfully',
        operation: ProductOperation.update,
        products: _cachedProducts!,
      ));

      emit(ProductsLoaded(
        products: _cachedProducts!,
        filteredProducts: _cachedProducts!,
      ));
    } catch (e) {
      emit(ProductError(
        message: e.toString(),
        products: _cachedProducts,
      ));

      if (_cachedProducts != null && _cachedProducts!.isNotEmpty) {
        emit(ProductsLoaded(
          products: _cachedProducts!,
          filteredProducts: _cachedProducts!,
        ));
      }
    }
  }

  /// Handles deleting a product by ID
  Future<void> _onDeleteProduct(
      DeleteProductEvent event,
      Emitter<ProductState> emit,
      ) async {
    emit(ProductLoading(
      operation: ProductOperation.delete,
      products: _cachedProducts,
    ));

    try {
      final success = await productUseCases.deleteProduct(event.id);

      if (success) {
        if (_cachedProducts != null) {
          _cachedProducts!.removeWhere((prod) => prod.id == event.id);
        }

        emit(ProductOperationSuccess(
          message: 'Product deleted successfully',
          operation: ProductOperation.delete,
          products: _cachedProducts ?? [],
        ));

        emit(ProductsLoaded(
          products: _cachedProducts ?? [],
          filteredProducts: _cachedProducts ?? [],
        ));
      } else {
        throw Exception('Failed to delete product');
      }
    } catch (e) {
      emit(ProductError(
        message: e.toString(),
        products: _cachedProducts,
      ));

      if (_cachedProducts != null && _cachedProducts!.isNotEmpty) {
        emit(ProductsLoaded(
          products: _cachedProducts!,
          filteredProducts: _cachedProducts!,
        ));
      }
    }
  }

  /// Filters products by category ID
  Future<void> _onFilterProductsByCategory(
      FilterProductsByCategoryEvent event,
      Emitter<ProductState> emit,
      ) async {
    if (_cachedProducts == null || _cachedProducts!.isEmpty) {
      emit(ProductLoading(products: _cachedProducts));
      try {
        final products =
        await productUseCases.getProductsByCategory(event.categoryId);
        emit(ProductsLoaded(
          products: products,
          filteredProducts: products,
        ));
      } catch (e) {
        emit(ProductError(message: e.toString(), products: _cachedProducts));
      }
      return;
    }

    final filteredProducts = _cachedProducts!
        .where((product) => product.categoryId == event.categoryId)
        .toList();

    emit(ProductsLoaded(
      products: _cachedProducts!,
      filteredProducts: filteredProducts,
      searchQuery: 'Category Filter',
      isSearching: false,
    ));
  }

  /// Sets products directly in the bloc, typically from another data source
  void _onSetProducts(
      SetProductsEvent event,
      Emitter<ProductState> emit,
      ) {
    _cachedProducts = event.products;
    emit(ProductsLoaded(
      products: event.products,
      filteredProducts: event.products,
    ));
  }
}