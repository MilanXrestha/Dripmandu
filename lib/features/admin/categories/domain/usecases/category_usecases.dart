import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

/// Encapsulates the business logic for category-related operations.
///
/// This class provides a clean interface for interacting with the category repository,
/// handling operations such as fetching, creating, updating, and deleting categories.
class CategoryUseCases {
  /// The repository responsible for category data operations.
  final CategoryRepository repository;

  CategoryUseCases(this.repository);

  /// Retrieves a list of all categories.
  ///
  /// Returns a list of [CategoryEntity] objects.
  Future<List<CategoryEntity>> getCategories() async {
    return await repository.getCategories();
  }

  /// Retrieves a single category by its unique identifier.
  ///
  /// [id] The unique identifier of the category.
  /// Returns a [CategoryEntity] representing the requested category.
  Future<CategoryEntity> getCategoryById(String id) async {
    return await repository.getCategoryById(id);
  }

  /// Creates a new category.
  ///
  /// [category] The category entity to be created.
  /// Returns the created [CategoryEntity].
  Future<CategoryEntity> createCategory(CategoryEntity category) async {
    return await repository.createCategory(category);
  }

  /// Updates an existing category.
  ///
  /// [category] The category entity with updated data.
  /// Returns the updated [CategoryEntity].
  Future<CategoryEntity> updateCategory(CategoryEntity category) async {
    return await repository.updateCategory(category);
  }

  /// Deletes a category by its unique identifier.
  ///
  /// [id] The unique identifier of the category to delete.
  /// Returns a [bool] indicating whether the deletion was successful.
  Future<bool> deleteCategory(String id) async {
    return await repository.deleteCategory(id);
  }
}
