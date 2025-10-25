import 'package:equatable/equatable.dart';
import '../../domain/entities/category_entity.dart';

/// Enum defining the types of operations performed on categories.
enum CategoryOperation { create, update, delete, none }

/// Base class for all category-related states.
abstract class CategoryState extends Equatable {
  const CategoryState();

  @override
  List<Object?> get props => [];
}

/// Initial state when the bloc is first created.
class CategoryInitial extends CategoryState {}

/// State indicating that categories are being loaded or an operation is in progress.
class CategoryLoading extends CategoryState {
  /// The type of operation being performed
  final CategoryOperation operation;

  /// Categories to display during loading, if available
  final List<CategoryEntity>? categories;

  const CategoryLoading({
    this.operation = CategoryOperation.none,
    this.categories,
  });

  @override
  List<Object?> get props => [operation, categories];
}

/// State when categories have been successfully loaded.
class CategoriesLoaded extends CategoryState {
  /// All available categories
  final List<CategoryEntity> categories;

  /// Categories filtered by search, if applicable
  final List<CategoryEntity> filteredCategories;

  /// Current search query, if any
  final String searchQuery;

  /// Whether a search is currently in progress
  final bool isSearching;

  const CategoriesLoaded({
    required this.categories,
    required this.filteredCategories,
    this.searchQuery = '',
    this.isSearching = false,
  });

  @override
  List<Object?> get props => [
    categories,
    filteredCategories,
    searchQuery,
    isSearching,
  ];

  /// Creates a copy of this state with optional new values.
  CategoriesLoaded copyWith({
    List<CategoryEntity>? categories,
    List<CategoryEntity>? filteredCategories,
    String? searchQuery,
    bool? isSearching,
  }) {
    return CategoriesLoaded(
      categories: categories ?? this.categories,
      filteredCategories: filteredCategories ?? this.filteredCategories,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
    );
  }
}

/// State when a single category has been loaded.
class CategoryLoaded extends CategoryState {
  final CategoryEntity category;

  const CategoryLoaded({required this.category});

  @override
  List<Object?> get props => [category];
}

/// State indicating a successful category operation (create, update, delete).
class CategoryOperationSuccess extends CategoryState {
  /// Success message
  final String message;

  /// Type of operation that succeeded
  final CategoryOperation operation;

  /// Updated list of categories after the operation
  final List<CategoryEntity> categories;

  const CategoryOperationSuccess({
    required this.message,
    required this.categories,
    this.operation = CategoryOperation.none,
  });

  @override
  List<Object?> get props => [message, operation, categories];
}

/// State indicating an error occurred during a category operation.
class CategoryError extends CategoryState {
  /// Error message
  final String message;

  /// Categories to display even when an error occurred, if available
  final List<CategoryEntity>? categories;

  const CategoryError({required this.message, this.categories});

  @override
  List<Object?> get props => [message, categories];
}
