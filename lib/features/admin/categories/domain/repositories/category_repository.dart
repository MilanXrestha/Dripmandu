import '../entities/category_entity.dart';

/// Abstract interface for category-related data operations.
///
/// Defines the contract for managing categories, including fetching,
/// creating, updating, and deleting categories.
abstract class CategoryRepository {
  /// Retrieves a list of all categories.
  Future<List<CategoryEntity>> getCategories();

  /// Retrieves a single category by its unique identifier.
  ///
  /// [id] The unique identifier of the category.
  Future<CategoryEntity> getCategoryById(String id);

  /// Creates a new category.
  ///
  /// [category] The category entity to be created.
  Future<CategoryEntity> createCategory(CategoryEntity category);

  /// Updates an existing category.
  ///
  /// [category] The category entity with updated data.
  Future<CategoryEntity> updateCategory(CategoryEntity category);

  /// Deletes a category by its unique identifier.
  ///
  /// [id] The unique identifier of the category to delete.
  /// Returns a [bool] indicating whether the deletion was successful.
  Future<bool> deleteCategory(String id);
}
