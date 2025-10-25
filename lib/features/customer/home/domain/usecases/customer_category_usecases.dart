import '../../../../admin/categories/domain/entities/category_entity.dart';
import '../../data/repositories/customer_category_repository_impl.dart';

class CustomerCategoryUseCases {
  final CustomerCategoryRepositoryImpl repository;

  CustomerCategoryUseCases(this.repository);

  Future<List<CategoryEntity>> getCategories({bool forceRefresh = false}) async {
    if (forceRefresh) {
      // Could implement force refresh logic here
    }
    return await repository.getCategories();
  }

  Future<CategoryEntity> getCategoryById(String id) async {
    return await repository.getCategoryById(id);
  }
}