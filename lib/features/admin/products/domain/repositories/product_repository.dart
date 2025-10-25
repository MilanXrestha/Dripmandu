import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<List<ProductEntity>> getProducts({int? limit, int? offset});

  Future<ProductEntity> getProductById(String id);

  Future<ProductEntity> createProduct(ProductEntity product);

  Future<ProductEntity> updateProduct(ProductEntity product);

  Future<bool> deleteProduct(String id);

  Future<List<ProductEntity>> searchProducts(String query);

  Future<List<ProductEntity>> getProductsByCategory(String categoryId);

  // NEW METHODS
  Future<List<ProductEntity>> getFeaturedProducts({int limit = 10});

  Future<List<ProductEntity>> getNewArrivalProducts({int limit = 10});

  Future<List<ProductEntity>> getTopRatedProducts({int limit = 10});

  Future<List<ProductEntity>> getBestDealProducts({int limit = 10});
}
