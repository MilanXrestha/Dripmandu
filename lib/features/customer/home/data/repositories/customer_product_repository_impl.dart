import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../admin/products/domain/repositories/product_repository.dart';
import '../../../../admin/products/data/datasources/local/product_local_datasource.dart';
import '../../../../admin/products/data/datasources/remote/product_remote_datasource.dart';
import '../../../../../core/network/network_info.dart';
import '../../../../../core/error/exceptions.dart';
import '../models/product_type.dart';

class CustomerProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  final Map<ProductType, List<ProductEntity>> _productCache = {};
  bool _hasLoadedAllProducts = false;

  CustomerProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  /// Get all products and populate the different product type caches
  Future<List<ProductEntity>> _loadAndCacheAllProducts({bool forceRefresh = false}) async {
    if (_hasLoadedAllProducts && !forceRefresh) {
      
      return _productCache[ProductType.all] ?? [];
    }

    if (forceRefresh) {
      
      clearCache();
    }

    try {
      if (await networkInfo.isConnected) {
        try {
          final products = await remoteDataSource.getProducts(limit: 100);
          

          await localDataSource.cacheProducts(products);
          _organizeProductsByType(products);
          _hasLoadedAllProducts = true;

          return products;
        } on ServerException catch (e) {
          
          return _loadFromLocalCache();
        }
      } else {
        
        return _loadFromLocalCache();
      }
    } catch (e) {
      
      return _loadFromLocalCache(isLastResort: true);
    }
  }

  Future<List<ProductEntity>> _loadFromLocalCache({bool isLastResort = false}) async {
    try {
      final cachedProducts = await localDataSource.getCachedProducts();
      if (cachedProducts.isNotEmpty) {
        
        _organizeProductsByType(cachedProducts);
        _hasLoadedAllProducts = true;
        return cachedProducts;
      }
      throw Exception('No cached product data available');
    } catch (e) {
      
      if (isLastResort) {
        return [];
      }
      throw Exception('Failed to load products: $e');
    }
  }

  void _organizeProductsByType(List<ProductEntity> products) {
    _productCache.clear();

    _productCache[ProductType.all] = products;

    _productCache[ProductType.featured] = products
        .where((p) => p.isFeatured && p.images.isNotEmpty && p.stockQuantity > 0)
        .toList();

    _productCache[ProductType.newArrival] = products
        .where((p) => p.isNewArrival && p.images.isNotEmpty && p.stockQuantity > 0)
        .toList();

    _productCache[ProductType.topRated] = products
        .where((p) => p.isTopRated && p.images.isNotEmpty && p.stockQuantity > 0)
        .toList();

    final discountedProducts = products
        .where((p) =>
    p.discountPrice != null &&
        p.discountPrice! > 0 &&
        p.discountPrice! < p.price &&
        p.images.isNotEmpty &&
        p.stockQuantity > 0)
        .toList();

    discountedProducts.sort((a, b) {
      final discountA = ((a.price - a.discountPrice!) / a.price) * 100;
      final discountB = ((b.price - b.discountPrice!) / b.price) * 100;
      return discountB.compareTo(discountA);
    });

    _productCache[ProductType.bestDeal] = discountedProducts;

    
    _productCache.forEach((type, products) {
      
    });
  }

  Future<List<ProductEntity>> getProductsByType(
      ProductType type, {
        int? limit,
        bool forceRefresh = false,
      }) async {
    if (!_hasLoadedAllProducts || forceRefresh) {
      await _loadAndCacheAllProducts(forceRefresh: forceRefresh);
    }

    final products = _productCache[type] ?? [];
    return limit != null ? products.take(limit).toList() : products;
  }

  @override
  Future<List<ProductEntity>> getProducts({int? limit, int? offset, bool forceRefresh = false}) async {
    await _loadAndCacheAllProducts(forceRefresh: forceRefresh);
    final products = _productCache[ProductType.all] ?? [];

    if (limit == null && offset == null) {
      return products;
    }

    final end = offset != null && limit != null ? offset + limit : products.length;
    final start = offset ?? 0;

    if (start >= products.length) {
      return [];
    }

    return products.sublist(start, end > products.length ? products.length : end);
  }

  @override
  Future<ProductEntity> getProductById(String id) async {
    if (_hasLoadedAllProducts) {
      final allProducts = _productCache[ProductType.all] ?? [];
      final product = allProducts.where((p) => p.id == id).firstOrNull;
      if (product != null) {
        
        return product;
      }
    }

    if (await networkInfo.isConnected) {
      try {
        final product = await remoteDataSource.getProductById(id);
        return product;
      } on ServerException catch (e) {
        final cachedProducts = await localDataSource.getCachedProducts();
        try {
          final product = cachedProducts.firstWhere((p) => p.id == id);
          return product;
        } catch (_) {
          throw Exception(e.message);
        }
      }
    } else {
      final cachedProducts = await localDataSource.getCachedProducts();
      try {
        final product = cachedProducts.firstWhere((p) => p.id == id);
        return product;
      } catch (_) {
        throw Exception('No internet connection and product not found in cache');
      }
    }
  }

  @override
  Future<List<ProductEntity>> getProductsByCategory(String categoryId) async {
    

    if (_hasLoadedAllProducts) {
      final allProducts = _productCache[ProductType.all] ?? [];
      final categoryProducts = allProducts
          .where((p) => p.categoryId == categoryId && p.stockQuantity > 0)
          .toList();

      if (categoryProducts.isNotEmpty) {
        
        return categoryProducts;
      } else {
        
      }
    }

    if (!_hasLoadedAllProducts) {
      
      await _loadAndCacheAllProducts();

      final allProducts = _productCache[ProductType.all] ?? [];
      final categoryProducts = allProducts
          .where((p) => p.categoryId == categoryId && p.stockQuantity > 0)
          .toList();

      if (categoryProducts.isNotEmpty) {
        
        return categoryProducts;
      }
    }

    if (await networkInfo.isConnected) {
      try {
        
        final products = await remoteDataSource.getProductsByCategory(categoryId);
        
        return products.where((p) => p.stockQuantity > 0).toList();
      } on ServerException catch (e) {
        

        final cachedProducts = await localDataSource.getCachedProducts();
        final categoryProducts = cachedProducts
            .where((p) => p.categoryId == categoryId && p.stockQuantity > 0)
            .toList();

        if (categoryProducts.isNotEmpty) {
          
          return categoryProducts;
        }

        throw Exception(e.message);
      }
    } else {
      

      final cachedProducts = await localDataSource.getCachedProducts();
      final categoryProducts = cachedProducts
          .where((p) => p.categoryId == categoryId && p.stockQuantity > 0)
          .toList();

      if (categoryProducts.isNotEmpty) {
        
        return categoryProducts;
      }

      throw Exception('No internet connection and no cached products for this category');
    }
  }

  @override
  Future<List<ProductEntity>> searchProducts(String query) async {
    if (await networkInfo.isConnected) {
      try {
        final results = await remoteDataSource.searchProducts(query);
        return results;
      } on ServerException catch (e) {
        
        return _searchLocalProducts(query);
      }
    } else {
      return _searchLocalProducts(query);
    }
  }

  Future<List<ProductEntity>> _searchLocalProducts(String query) async {
    final searchTerm = query.toLowerCase();

    if (_hasLoadedAllProducts) {
      final allProducts = _productCache[ProductType.all] ?? [];
      return _filterProductsBySearchTerm(allProducts, searchTerm);
    }

    final cachedProducts = await localDataSource.getCachedProducts();
    return _filterProductsBySearchTerm(cachedProducts, searchTerm);
  }

  List<ProductEntity> _filterProductsBySearchTerm(List<ProductEntity> products, String searchTerm) {
    return products.where((product) {
      return product.nameEn.toLowerCase().contains(searchTerm) ||
          product.nameNp.toLowerCase().contains(searchTerm) ||
          product.descriptionEn.toLowerCase().contains(searchTerm) ||
          product.descriptionNp.toLowerCase().contains(searchTerm) ||
          (product.categoryNameEn?.toLowerCase().contains(searchTerm) ?? false) ||
          (product.categoryNameNp?.toLowerCase().contains(searchTerm) ?? false);
    }).toList();
  }

  // ========================================
  // NEW METHODS - SPECIFIC PRODUCT TYPES
  // ========================================

  @override
  Future<List<ProductEntity>> getFeaturedProducts({int limit = 10}) async {
    if (await networkInfo.isConnected) {
      try {
        
        final products = await remoteDataSource.getFeaturedProducts(limit: limit);
        

        // Log review stats for debugging
        for (var product in products) {
          
        }

        return products;
      } on ServerException catch (e) {
        
        return _getFeaturedFromCache(limit);
      }
    } else {
      
      return _getFeaturedFromCache(limit);
    }
  }

  Future<List<ProductEntity>> _getFeaturedFromCache(int limit) async {
    if (_hasLoadedAllProducts && _productCache[ProductType.featured] != null) {
      final products = _productCache[ProductType.featured]!.take(limit).toList();
      
      return products;
    }

    final cachedProducts = await localDataSource.getCachedProducts();
    final featured = cachedProducts
        .where((p) => p.isFeatured && p.images.isNotEmpty && p.stockQuantity > 0)
        .take(limit)
        .toList();

    if (featured.isNotEmpty) {
      
      return featured;
    }

    throw Exception('No internet connection and no cached featured products');
  }

  @override
  Future<List<ProductEntity>> getNewArrivalProducts({int limit = 10}) async {
    if (await networkInfo.isConnected) {
      try {
        
        final products = await remoteDataSource.getNewArrivalProducts(limit: limit);
        
        return products;
      } on ServerException catch (e) {
        
        return _getNewArrivalsFromCache(limit);
      }
    } else {
      
      return _getNewArrivalsFromCache(limit);
    }
  }

  Future<List<ProductEntity>> _getNewArrivalsFromCache(int limit) async {
    if (_hasLoadedAllProducts && _productCache[ProductType.newArrival] != null) {
      final products = _productCache[ProductType.newArrival]!.take(limit).toList();
      
      return products;
    }

    final cachedProducts = await localDataSource.getCachedProducts();
    final newArrivals = cachedProducts
        .where((p) => p.isNewArrival && p.images.isNotEmpty && p.stockQuantity > 0)
        .take(limit)
        .toList();

    if (newArrivals.isNotEmpty) {
      
      return newArrivals;
    }

    throw Exception('No internet connection and no cached new arrival products');
  }

  @override
  Future<List<ProductEntity>> getTopRatedProducts({int limit = 10}) async {
    if (await networkInfo.isConnected) {
      try {
        
        final products = await remoteDataSource.getTopRatedProducts(limit: limit);
        
        return products;
      } on ServerException catch (e) {
        
        return _getTopRatedFromCache(limit);
      }
    } else {
      
      return _getTopRatedFromCache(limit);
    }
  }

  Future<List<ProductEntity>> _getTopRatedFromCache(int limit) async {
    if (_hasLoadedAllProducts && _productCache[ProductType.topRated] != null) {
      final products = _productCache[ProductType.topRated]!.take(limit).toList();
      
      return products;
    }

    final cachedProducts = await localDataSource.getCachedProducts();
    final topRated = cachedProducts
        .where((p) => p.isTopRated && p.images.isNotEmpty && p.stockQuantity > 0)
        .take(limit)
        .toList();

    if (topRated.isNotEmpty) {
      
      return topRated;
    }

    throw Exception('No internet connection and no cached top rated products');
  }

  @override
  Future<List<ProductEntity>> getBestDealProducts({int limit = 10}) async {
    if (await networkInfo.isConnected) {
      try {
        
        final products = await remoteDataSource.getBestDealProducts(limit: limit);
        
        return products;
      } on ServerException catch (e) {
        
        return _getBestDealsFromCache(limit);
      }
    } else {
      
      return _getBestDealsFromCache(limit);
    }
  }

  Future<List<ProductEntity>> _getBestDealsFromCache(int limit) async {
    if (_hasLoadedAllProducts && _productCache[ProductType.bestDeal] != null) {
      final products = _productCache[ProductType.bestDeal]!.take(limit).toList();
      
      return products;
    }

    final cachedProducts = await localDataSource.getCachedProducts();
    final bestDeals = cachedProducts
        .where((p) =>
    p.discountPrice != null &&
        p.discountPrice! > 0 &&
        p.discountPrice! < p.price &&
        p.images.isNotEmpty &&
        p.stockQuantity > 0)
        .toList();

    // Sort by discount percentage
    bestDeals.sort((a, b) {
      final discountA = ((a.price - a.discountPrice!) / a.price) * 100;
      final discountB = ((b.price - b.discountPrice!) / b.price) * 100;
      return discountB.compareTo(discountA);
    });

    final limitedDeals = bestDeals.take(limit).toList();

    if (limitedDeals.isNotEmpty) {
      
      return limitedDeals;
    }

    throw Exception('No internet connection and no cached best deal products');
  }

  // ========================================
  // HELPER METHODS
  // ========================================

  List<ProductEntity> getCachedProducts() {
    return _productCache[ProductType.all] ?? [];
  }

  bool hasLoadedProducts() {
    return _hasLoadedAllProducts;
  }

  List<ProductEntity> getCachedProductsByType(ProductType type) {
    return _productCache[type] ?? [];
  }

  List<ProductEntity> getCachedProductsByCategory(String categoryId) {
    final allProducts = _productCache[ProductType.all] ?? [];
    return allProducts
        .where((p) => p.categoryId == categoryId && p.stockQuantity > 0)
        .toList();
  }

  int getCachedProductCount() {
    return _productCache[ProductType.all]?.length ?? 0;
  }

  void clearCache() {
    
    _productCache.clear();
    _hasLoadedAllProducts = false;
  }

  // ========================================
  // UNSUPPORTED OPERATIONS (CUSTOMER APP)
  // ========================================

  @override
  Future<ProductEntity> createProduct(ProductEntity product) async {
    throw UnsupportedError('Create product not supported in customer app');
  }

  @override
  Future<ProductEntity> updateProduct(ProductEntity product) async {
    throw UnsupportedError('Update product not supported in customer app');
  }

  @override
  Future<bool> deleteProduct(String id) async {
    throw UnsupportedError('Delete product not supported in customer app');
  }
}