import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../data/models/product_type.dart';
import '../../data/repositories/customer_product_repository_impl.dart';

class CustomerProductUseCases {
  final CustomerProductRepositoryImpl repository;

  CustomerProductUseCases(this.repository);

  // ========================================
  // FEATURED PRODUCTS - From API endpoint
  // ========================================
  Future<List<ProductEntity>> getFeaturedProducts({
    int limit = 10,  // 💡 Limit: Only load what's needed for home screen
    bool forceRefresh = false,
  }) async {
    

    // NEW: Call the specific API endpoint method
    final products = await repository.getFeaturedProducts(limit: limit);

    // Debug logging
    
    for (var i = 0; i < products.length && i < 3; i++) {
      final p = products[i];
      
    }

    return products;
  }

  // ========================================
  // NEW ARRIVALS - From API endpoint
  // ========================================
  Future<List<ProductEntity>> getNewArrivals({
    int limit = 10,  // 💡 Limit: Prevents loading hundreds of products
    bool forceRefresh = false,
  }) async {
    

    // NEW: Call the specific API endpoint method
    final products = await repository.getNewArrivalProducts(limit: limit);

    
    return products;
  }

  // ========================================
  // TOP RATED - From API endpoint
  // ========================================
  Future<List<ProductEntity>> getTopRatedProducts({
    int limit = 10,  // 💡 Limit: Show only top 10 rated products
    bool forceRefresh = false,
  }) async {
    

    // NEW: Call the specific API endpoint method
    final products = await repository.getTopRatedProducts(limit: limit);

    
    return products;
  }

  // ========================================
  // BEST DEALS - From API endpoint
  // ========================================
  Future<List<ProductEntity>> getBestDeals({
    int limit = 10,  // 💡 Limit: Show best 10 deals on home screen
    bool forceRefresh = false,
  }) async {
    

    // NEW: Call the specific API endpoint method
    final products = await repository.getBestDealProducts(limit: limit);

    
    return products;
  }

  // ========================================
  // GET PRODUCT BY ID
  // ========================================
  Future<ProductEntity> getProductById(String id) async {
    return await repository.getProductById(id);
  }

  // ========================================
  // GET PRODUCTS BY CATEGORY
  // ========================================
  Future<List<ProductEntity>> getProductsByCategory(String categoryId) async {
    try {
      
      final products = await repository.getProductsByCategory(categoryId);
      final filteredProducts = products.where((p) => p.categoryId == categoryId).toList();
      
      return filteredProducts;
    } catch (e) {
      
      return [];
    }
  }

  // ========================================
  // SEARCH PRODUCTS
  // ========================================
  Future<List<ProductEntity>> searchProducts(String query) async {
    
    return await repository.searchProducts(query);
  }

  // ========================================
  // GET ALL PRODUCTS (for other uses)
  // ========================================
  Future<List<ProductEntity>> getAllProducts({
    int? limit,
    int? offset,
    bool forceRefresh = false,
  }) async {
    return await repository.getProducts(
      limit: limit,
      offset: offset,
      forceRefresh: forceRefresh,
    );
  }

  // ========================================
  // LEGACY: Get products by type (for backward compatibility)
  // ========================================
  Future<List<ProductEntity>> getProductsByType(
      String type, {
        int? limit,
        bool forceRefresh = false,
      }) async {
    // Map to specific methods for better API usage
    final productType = ProductTypeExtension.fromString(type);

    switch (productType) {
      case ProductType.featured:
        return getFeaturedProducts(limit: limit ?? 10, forceRefresh: forceRefresh);
      case ProductType.newArrival:
        return getNewArrivals(limit: limit ?? 10, forceRefresh: forceRefresh);
      case ProductType.topRated:
        return getTopRatedProducts(limit: limit ?? 10, forceRefresh: forceRefresh);
      case ProductType.bestDeal:
        return getBestDeals(limit: limit ?? 10, forceRefresh: forceRefresh);
      default:
      // Fallback to old method for other types
        return await repository.getProductsByType(
          productType,
          limit: limit,
          forceRefresh: forceRefresh,
        );
    }
  }

  // ========================================
  // CACHE MANAGEMENT
  // ========================================
  void clearCache() {
    
    repository.clearCache();
  }

  // Check if products are loaded
  bool hasLoadedProducts() {
    return repository.hasLoadedProducts();
  }

  // Get cached product count
  int getCachedProductCount() {
    return repository.getCachedProductCount();
  }
}