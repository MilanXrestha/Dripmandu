import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/local/product_local_datasource.dart';
import '../datasources/remote/product_remote_datasource.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<ProductEntity>> getProducts({int? limit, int? offset}) async {
    if (await networkInfo.isConnected) {
      try {
        final products = await remoteDataSource.getProducts(limit: limit, offset: offset);
        await localDataSource.cacheProducts(products.map((e) => ProductModel.fromEntity(e)).toList());
        return products;
      } on ServerException catch (e) {
        final cached = await localDataSource.getCachedProducts();
        if (cached.isNotEmpty) return cached;
        throw Exception(e.message);
      }
    } else {
      final cached = await localDataSource.getCachedProducts();
      if (cached.isNotEmpty) return cached;
      throw Exception('No internet connection and no cached data available');
    }
  }

  @override
  Future<ProductEntity> getProductById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final p = await remoteDataSource.getProductById(id);
        return p;
      } on ServerException catch (e) {
        final cached = await localDataSource.getCachedProducts();
        try {
          return cached.firstWhere((c) => c.id == id);
        } catch (_) {
          throw Exception(e.message);
        }
      }
    } else {
      final cached = await localDataSource.getCachedProducts();
      try {
        return cached.firstWhere((c) => c.id == id);
      } catch (_) {
        throw Exception('No internet connection and product not found in cache');
      }
    }
  }

  @override
  Future<ProductEntity> createProduct(ProductEntity product) async {
    if (await networkInfo.isConnected) {
      try {
        final created = await remoteDataSource.createProduct(ProductModel.fromEntity(product));
        final cached = await localDataSource.getCachedProducts();
        cached.add(created as ProductModel);
        await localDataSource.cacheProducts(cached);
        return created;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<ProductEntity> updateProduct(ProductEntity product) async {
    if (await networkInfo.isConnected) {
      try {
        final updated = await remoteDataSource.updateProduct(ProductModel.fromEntity(product));
        final cached = await localDataSource.getCachedProducts();
        final idx = cached.indexWhere((c) => c.id == updated.id);
        if (idx != -1) cached[idx] = updated as ProductModel;
        await localDataSource.cacheProducts(cached);
        return updated;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<bool> deleteProduct(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final ok = await remoteDataSource.deleteProduct(id);
        if (ok) {
          final cached = await localDataSource.getCachedProducts();
          cached.removeWhere((c) => c.id == id);
          await localDataSource.cacheProducts(cached);
        }
        return ok;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<List<ProductEntity>> searchProducts(String query) async {
    if (await networkInfo.isConnected) {
      try {
        final res = await remoteDataSource.searchProducts(query);
        return res;
      } on ServerException catch (e) {
        final cached = await localDataSource.getCachedProducts();
        final q = query.toLowerCase();
        final local = cached.where((p) =>
        p.nameEn.toLowerCase().contains(q) ||
            p.nameNp.toLowerCase().contains(q) ||
            (p.categoryNameEn ?? '').toLowerCase().contains(q) ||
            (p.categoryNameNp ?? '').toLowerCase().contains(q)).toList();
        if (local.isNotEmpty) return local;
        throw Exception(e.message);
      }
    } else {
      final cached = await localDataSource.getCachedProducts();
      final q = query.toLowerCase();
      final local = cached.where((p) =>
      p.nameEn.toLowerCase().contains(q) ||
          p.nameNp.toLowerCase().contains(q) ||
          (p.categoryNameEn ?? '').toLowerCase().contains(q) ||
          (p.categoryNameNp ?? '').toLowerCase().contains(q)).toList();
      if (local.isNotEmpty) return local;
      throw Exception('No internet connection and no results in cache');
    }
  }

  @override
  Future<List<ProductEntity>> getProductsByCategory(String categoryId) async {
    if (await networkInfo.isConnected) {
      try {
        final res = await remoteDataSource.getProductsByCategory(categoryId);
        return res;
      } on ServerException catch (e) {
        final cached = await localDataSource.getCachedProducts();
        final local = cached.where((p) => p.categoryId == categoryId).toList();
        if (local.isNotEmpty) return local;
        throw Exception(e.message);
      }
    } else {
      final cached = await localDataSource.getCachedProducts();
      final local = cached.where((p) => p.categoryId == categoryId).toList();
      if (local.isNotEmpty) return local;
      throw Exception('No internet connection and no cached data available');
    }
  }

  // ========================================
  // NEW METHODS
  // ========================================

  @override
  Future<List<ProductEntity>> getFeaturedProducts({int limit = 10}) async {
    if (await networkInfo.isConnected) {
      try {
        final products = await remoteDataSource.getFeaturedProducts(limit: limit);
        // Optionally cache featured products separately
        return products;
      } on ServerException catch (e) {
        // Try to get featured from cache
        final cached = await localDataSource.getCachedProducts();
        final featured = cached.where((p) => p.isFeatured).take(limit).toList();
        if (featured.isNotEmpty) return featured;
        throw Exception(e.message);
      }
    } else {
      final cached = await localDataSource.getCachedProducts();
      final featured = cached.where((p) => p.isFeatured).take(limit).toList();
      if (featured.isNotEmpty) return featured;
      throw Exception('No internet connection and no cached data available');
    }
  }

  @override
  Future<List<ProductEntity>> getNewArrivalProducts({int limit = 10}) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.getNewArrivalProducts(limit: limit);
      } on ServerException catch (e) {
        // Try to get new arrivals from cache
        final cached = await localDataSource.getCachedProducts();
        final newArrivals = cached.where((p) => p.isNewArrival).take(limit).toList();
        if (newArrivals.isNotEmpty) return newArrivals;
        throw Exception(e.message);
      }
    } else {
      final cached = await localDataSource.getCachedProducts();
      final newArrivals = cached.where((p) => p.isNewArrival).take(limit).toList();
      if (newArrivals.isNotEmpty) return newArrivals;
      throw Exception('No internet connection');
    }
  }

  @override
  Future<List<ProductEntity>> getTopRatedProducts({int limit = 10}) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.getTopRatedProducts(limit: limit);
      } on ServerException catch (e) {
        // Try to get top rated from cache
        final cached = await localDataSource.getCachedProducts();
        final topRated = cached.where((p) => p.isTopRated).take(limit).toList();
        if (topRated.isNotEmpty) return topRated;
        throw Exception(e.message);
      }
    } else {
      final cached = await localDataSource.getCachedProducts();
      final topRated = cached.where((p) => p.isTopRated).take(limit).toList();
      if (topRated.isNotEmpty) return topRated;
      throw Exception('No internet connection');
    }
  }

  @override
  Future<List<ProductEntity>> getBestDealProducts({int limit = 10}) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.getBestDealProducts(limit: limit);
      } on ServerException catch (e) {
        // Try to get best deals from cache
        final cached = await localDataSource.getCachedProducts();
        final bestDeals = cached.where((p) => p.isBestDeal).take(limit).toList();
        if (bestDeals.isNotEmpty) return bestDeals;
        throw Exception(e.message);
      }
    } else {
      final cached = await localDataSource.getCachedProducts();
      final bestDeals = cached.where((p) => p.isBestDeal).take(limit).toList();
      if (bestDeals.isNotEmpty) return bestDeals;
      throw Exception('No internet connection');
    }
  }
}