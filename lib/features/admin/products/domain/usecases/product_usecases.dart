import '../entities/product_entity.dart';
import '../repositories/product_repository.dart';

class ProductUseCases {
  final ProductRepository repository;

  ProductUseCases(this.repository);

  Future<List<ProductEntity>> getProducts({int? limit, int? offset}) async {
    return await repository.getProducts(limit: limit, offset: offset);
  }

  Future<ProductEntity> getProductById(String id) async {
    return await repository.getProductById(id);
  }

  Future<ProductEntity> createProduct(ProductEntity product) async {
    return await repository.createProduct(product);
  }

  Future<ProductEntity> updateProduct(ProductEntity product) async {
    return await repository.updateProduct(product);
  }

  Future<bool> deleteProduct(String id) async {
    return await repository.deleteProduct(id);
  }

  Future<List<ProductEntity>> searchProducts(String query) async {
    return await repository.searchProducts(query);
  }

  Future<List<ProductEntity>> getProductsByCategory(String categoryId) async {
    return await repository.getProductsByCategory(categoryId);
  }

  // ========================================
  // NEW USE CASES
  // ========================================

  Future<List<ProductEntity>> getFeaturedProducts({int limit = 10}) async {
    return await repository.getFeaturedProducts(limit: limit);
  }

  Future<List<ProductEntity>> getNewArrivalProducts({int limit = 10}) async {
    return await repository.getNewArrivalProducts(limit: limit);
  }

  Future<List<ProductEntity>> getTopRatedProducts({int limit = 10}) async {
    return await repository.getTopRatedProducts(limit: limit);
  }

  Future<List<ProductEntity>> getBestDealProducts({int limit = 10}) async {
    return await repository.getBestDealProducts(limit: limit);
  }
}