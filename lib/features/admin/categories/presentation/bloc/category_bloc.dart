import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/usecases/category_usecases.dart';
import 'category_event.dart';
import 'category_state.dart';

/// Manages the state of categories in the application using the BLoC pattern.
///
/// This BLoC handles loading, refreshing, searching, creating, updating, and deleting
/// categories, maintaining a cache of categories to optimize performance.
class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  /// Use case for interacting with category-related operations.
  final CategoryUseCases categoryUseCases;

  /// Cache of categories to avoid unnecessary API calls.
  List<CategoryEntity>? _cachedCategories;

  CategoryBloc({required this.categoryUseCases}) : super(CategoryInitial()) {
    // Register event handlers for category-related events.
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<RefreshCategoriesEvent>(_onRefreshCategories);
    on<SearchCategoriesEvent>(_onSearchCategories);
    on<ClearSearchEvent>(_onClearSearch);
    on<GetCategoryEvent>(_onGetCategory);
    on<AddCategoryEvent>(_onAddCategory);
    on<UpdateCategoryEvent>(_onUpdateCategory);
    on<DeleteCategoryEvent>(_onDeleteCategory);
    on<SetCategoriesEvent>(_onSetCategories);
  }

  /// Handles the [LoadCategoriesEvent] to load categories, using cache if available.
  Future<void> _onLoadCategories(
    LoadCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    // Return cached categories if available and non-empty.
    if (_cachedCategories != null && _cachedCategories!.isNotEmpty) {
      emit(
        CategoriesLoaded(
          categories: _cachedCategories!,
          filteredCategories: _cachedCategories!,
        ),
      );
      return;
    }

    // Emit loading state and fetch categories from the repository.
    emit(const CategoryLoading());
    try {
      final categories = await categoryUseCases.getCategories();
      _cachedCategories = categories;
      emit(
        CategoriesLoaded(
          categories: categories,
          filteredCategories: categories,
        ),
      );
    } catch (e) {
      emit(CategoryError(message: e.toString()));
    }
  }

  /// Handles the [RefreshCategoriesEvent] to force-refresh categories from the API.
  Future<void> _onRefreshCategories(
    RefreshCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    // Emit loading state, preserving existing categories during refresh.
    emit(CategoryLoading(categories: _cachedCategories));

    try {
      final categories = await categoryUseCases.getCategories();
      _cachedCategories = categories;
      emit(
        CategoriesLoaded(
          categories: categories,
          filteredCategories: categories,
        ),
      );
    } catch (e) {
      // Handle errors, falling back to cached categories if available.
      if (_cachedCategories != null && _cachedCategories!.isNotEmpty) {
        emit(
          CategoryError(message: e.toString(), categories: _cachedCategories),
        );
        emit(
          CategoriesLoaded(
            categories: _cachedCategories!,
            filteredCategories: _cachedCategories!,
          ),
        );
      } else {
        emit(CategoryError(message: e.toString()));
      }
    }
  }

  /// Handles the [SearchCategoriesEvent] to filter categories based on a search query.
  void _onSearchCategories(
    SearchCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) {
    // Return if no cached categories are available.
    if (_cachedCategories == null || _cachedCategories!.isEmpty) {
      return;
    }

    final query = event.query.trim();

    // Handle empty search query by showing all categories.
    if (query.isEmpty) {
      emit(
        CategoriesLoaded(
          categories: _cachedCategories!,
          filteredCategories: _cachedCategories!,
          searchQuery: '',
          isSearching: false,
        ),
      );
      return;
    }

    // Perform search and emit filtered results.
    final filteredCategories = _performSearch(_cachedCategories!, query);
    emit(
      CategoriesLoaded(
        categories: _cachedCategories!,
        filteredCategories: filteredCategories,
        searchQuery: query,
        isSearching: false,
      ),
    );
  }

  /// Filters categories based on a search query, matching name or description.
  List<CategoryEntity> _performSearch(
    List<CategoryEntity> categories,
    String query,
  ) {
    final searchTerm = query.toLowerCase().trim();
    if (searchTerm.isEmpty) return categories;

    return categories.where((category) {
      final englishName = category.nameEn.toLowerCase();
      final nepaliName = category.nameNp.toLowerCase();
      final englishDescription = category.descriptionEn.toLowerCase();
      final nepaliDescription = category.descriptionNp.toLowerCase();

      return englishName.contains(searchTerm) ||
          nepaliName.contains(searchTerm) ||
          englishDescription.contains(searchTerm) ||
          nepaliDescription.contains(searchTerm);
    }).toList();
  }

  /// Handles the [ClearSearchEvent] to reset the search and show all categories.
  void _onClearSearch(ClearSearchEvent event, Emitter<CategoryState> emit) {
    if (_cachedCategories != null) {
      emit(
        CategoriesLoaded(
          categories: _cachedCategories!,
          filteredCategories: _cachedCategories!,
          searchQuery: '',
          isSearching: false,
        ),
      );
    }
  }

  /// Handles the [GetCategoryEvent] to fetch a single category by ID.
  Future<void> _onGetCategory(
    GetCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    try {
      final category = await categoryUseCases.getCategoryById(event.id);
      emit(CategoryLoaded(category: category));
    } catch (e) {
      emit(CategoryError(message: e.toString()));
    }
  }

  /// Handles the [AddCategoryEvent] to create a new category.
  Future<void> _onAddCategory(
    AddCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    // Emit loading state with create operation.
    emit(const CategoryLoading(operation: CategoryOperation.create));

    try {
      final createdCategory = await categoryUseCases.createCategory(
        event.category,
      );

      // Update cache with the new category.
      if (_cachedCategories != null) {
        _cachedCategories = [..._cachedCategories!, createdCategory];
      } else {
        _cachedCategories = [createdCategory];
      }

      // Emit success and updated categories list.
      emit(
        CategoryOperationSuccess(
          message: 'Category created successfully',
          operation: CategoryOperation.create,
          categories: _cachedCategories!,
        ),
      );
      emit(
        CategoriesLoaded(
          categories: _cachedCategories!,
          filteredCategories: _cachedCategories!,
        ),
      );
    } catch (e) {
      // Handle errors, restoring previous state if possible.
      emit(CategoryError(message: e.toString(), categories: _cachedCategories));
      if (_cachedCategories != null && _cachedCategories!.isNotEmpty) {
        emit(
          CategoriesLoaded(
            categories: _cachedCategories!,
            filteredCategories: _cachedCategories!,
          ),
        );
      }
    }
  }

  /// Handles the [UpdateCategoryEvent] to update an existing category.
  Future<void> _onUpdateCategory(
    UpdateCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    // Emit loading state with update operation.
    emit(
      CategoryLoading(
        operation: CategoryOperation.update,
        categories: _cachedCategories,
      ),
    );

    try {
      final updatedCategory = await categoryUseCases.updateCategory(
        event.category,
      );

      // Update the cache with the modified category.
      if (_cachedCategories != null) {
        final index = _cachedCategories!.indexWhere(
          (cat) => cat.id == event.category.id,
        );
        if (index != -1) {
          _cachedCategories![index] = updatedCategory;
        }
      }

      // Emit success and updated categories list.
      emit(
        CategoryOperationSuccess(
          message: 'Category updated successfully',
          operation: CategoryOperation.update,
          categories: _cachedCategories!,
        ),
      );
      emit(
        CategoriesLoaded(
          categories: _cachedCategories!,
          filteredCategories: _cachedCategories!,
        ),
      );
    } catch (e) {
      // Handle errors, restoring previous state if possible.
      emit(CategoryError(message: e.toString(), categories: _cachedCategories));
      if (_cachedCategories != null && _cachedCategories!.isNotEmpty) {
        emit(
          CategoriesLoaded(
            categories: _cachedCategories!,
            filteredCategories: _cachedCategories!,
          ),
        );
      }
    }
  }

  /// Handles the [DeleteCategoryEvent] to delete a category by ID.
  Future<void> _onDeleteCategory(
    DeleteCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    // Emit loading state with delete operation.
    emit(
      CategoryLoading(
        operation: CategoryOperation.delete,
        categories: _cachedCategories,
      ),
    );

    try {
      final success = await categoryUseCases.deleteCategory(event.id);

      if (success) {
        // Update cache by removing the deleted category.
        if (_cachedCategories != null) {
          _cachedCategories!.removeWhere((cat) => cat.id == event.id);
        }

        // Emit success and updated categories list.
        emit(
          CategoryOperationSuccess(
            message: 'Category deleted successfully',
            operation: CategoryOperation.delete,
            categories: _cachedCategories ?? [],
          ),
        );
        emit(
          CategoriesLoaded(
            categories: _cachedCategories ?? [],
            filteredCategories: _cachedCategories ?? [],
          ),
        );
      } else {
        throw Exception('Failed to delete category');
      }
    } catch (e) {
      // Handle errors, restoring previous state if possible.
      emit(CategoryError(message: e.toString(), categories: _cachedCategories));
      if (_cachedCategories != null && _cachedCategories!.isNotEmpty) {
        emit(
          CategoriesLoaded(
            categories: _cachedCategories!,
            filteredCategories: _cachedCategories!,
          ),
        );
      }
    }
  }

  /// Handles the [SetCategoriesEvent] to directly set categories in the bloc.
  void _onSetCategories(SetCategoriesEvent event, Emitter<CategoryState> emit) {
    _cachedCategories = event.categories;
    emit(
      CategoriesLoaded(
        categories: event.categories,
        filteredCategories: event.categories,
      ),
    );
  }
}
