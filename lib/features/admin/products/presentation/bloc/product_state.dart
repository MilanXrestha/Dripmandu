import 'package:equatable/equatable.dart';
import '../../domain/entities/product_entity.dart';

/// Enum defining the types of operations performed on products.
enum ProductOperation { create, update, delete, none }

/// Base class for all product-related states.
abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

/// Initial state when the bloc is first created.
class ProductInitial extends ProductState {}

/// State indicating that products are being loaded or an operation is in progress.
class ProductLoading extends ProductState {
  /// The type of operation being performed
  final ProductOperation operation;

  /// Products to display during loading, if available
  final List<ProductEntity>? products;

  const ProductLoading({
    this.operation = ProductOperation.none,
    this.products,
  });

  @override
  List<Object?> get props => [operation, products];
}

/// State when products have been successfully loaded.
class ProductsLoaded extends ProductState {
  /// All available products
  final List<ProductEntity> products;

  /// Products filtered by search or category, if applicable
  final List<ProductEntity> filteredProducts;

  /// Current search query, if any
  final String searchQuery;

  /// Whether a search is currently in progress
  final bool isSearching;

  const ProductsLoaded({
    required this.products,
    required this.filteredProducts,
    this.searchQuery = '',
    this.isSearching = false,
  });

  @override
  List<Object?> get props => [
    products,
    filteredProducts,
    searchQuery,
    isSearching,
  ];

  /// Creates a copy of this state with optional new values.
  ProductsLoaded copyWith({
    List<ProductEntity>? products,
    List<ProductEntity>? filteredProducts,
    String? searchQuery,
    bool? isSearching,
  }) {
    return ProductsLoaded(
      products: products ?? this.products,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
    );
  }
}

/// State when a single product has been loaded.
class ProductLoaded extends ProductState {
  final ProductEntity product;

  const ProductLoaded({required this.product});

  @override
  List<Object?> get props => [product];
}

/// State indicating a successful product operation (create, update, delete).
class ProductOperationSuccess extends ProductState {
  /// Success message
  final String message;

  /// Type of operation that succeeded
  final ProductOperation operation;

  /// Updated list of products after the operation
  final List<ProductEntity> products;

  const ProductOperationSuccess({
    required this.message,
    required this.products,
    this.operation = ProductOperation.none,
  });

  @override
  List<Object?> get props => [message, operation, products];
}

/// State indicating an error occurred during a product operation.
class ProductError extends ProductState {
  /// Error message
  final String message;

  /// Products to display even when an error occurred, if available
  final List<ProductEntity>? products;

  const ProductError({required this.message, this.products});

  @override
  List<Object?> get props => [message, products];
}