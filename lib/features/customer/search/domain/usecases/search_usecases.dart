import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../home/data/repositories/customer_product_repository_impl.dart';
import '../../data/datasources/local/search_history_local_datasource.dart';
import '../../data/models/search_history_model.dart';

/// Use cases for product search functionality
/// Implements instant cache-based search with API fallback
class SearchUseCases {
  final CustomerProductRepositoryImpl repository;
  final SearchHistoryLocalDataSource historyDataSource;

  SearchUseCases({
    required this.repository,
    required this.historyDataSource,
  });

  /// Performs instant search from cached products
  /// No network delay - returns results immediately
  Future<List<ProductEntity>> searchProductsFromCache(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final searchTerm = query.toLowerCase().trim();

      // Retrieve all cached products instantly
      final allProducts = repository.getCachedProducts();

      if (allProducts.isEmpty) {
        return [];
      }

      // Filter products by search term
      final results = _filterProductsByQuery(allProducts, searchTerm);

      return results;
    } catch (e) {
      return [];
    }
  }

  /// Full search with cache-first strategy and API fallback
  /// Prioritizes cached results for instant response
  Future<List<ProductEntity>> searchProducts(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      // Attempt instant cache search first
      final cacheResults = await searchProductsFromCache(query);

      if (cacheResults.isNotEmpty) {
        // Save successful search to history
        await historyDataSource.addSearchQuery(query);
        return cacheResults;
      }

      // Fallback to API if cache is empty or has no results
      final results = await repository.searchProducts(query);

      // Filter out invalid products
      final validResults = results.where((product) =>
      product.images.isNotEmpty &&
          (product.nameEn.isNotEmpty || product.nameNp.isNotEmpty) &&
          product.stockQuantity > 0
      ).toList();

      // Save to history if results found
      if (validResults.isNotEmpty) {
        await historyDataSource.addSearchQuery(query);
      }

      return validResults;
    } catch (e) {
      // Final fallback to cache on any error
      return await searchProductsFromCache(query);
    }
  }

  /// Generates instant search suggestions from cache
  /// Returns up to 5 matching product names
  List<String> getSuggestionsFromCache(String query) {
    if (query.trim().isEmpty) return [];

    try {
      final searchTerm = query.toLowerCase().trim();

      // Retrieve cached products
      final allProducts = repository.getCachedProducts();

      if (allProducts.isEmpty) {
        return [];
      }

      final suggestions = <String>{};

      // Collect matching product names
      for (final product in allProducts.take(100)) {
        if (suggestions.length >= 5) break;

        if (product.nameEn.toLowerCase().contains(searchTerm)) {
          suggestions.add(product.nameEn);
        }
        if (product.nameNp.toLowerCase().contains(searchTerm)) {
          suggestions.add(product.nameNp);
        }
      }

      return suggestions.toList();
    } catch (e) {
      return [];
    }
  }

  /// Retrieves search history from local storage
  Future<List<SearchHistoryModel>> getSearchHistory() async {
    try {
      return await historyDataSource.getSearchHistory();
    } catch (e) {
      return [];
    }
  }

  /// Removes specific query from history
  Future<void> removeFromHistory(String query) async {
    await historyDataSource.removeSearchQuery(query);
  }

  /// Clears all search history
  Future<void> clearHistory() async {
    await historyDataSource.clearSearchHistory();
  }

  /// Checks if products are loaded in cache
  bool hasCachedProducts() {
    return repository.hasLoadedProducts();
  }

  /// Filters products by matching search term against multiple fields
  /// Searches in names, descriptions, and categories (both languages)
  List<ProductEntity> _filterProductsByQuery(List<ProductEntity> products, String searchTerm) {
    return products.where((product) {
      final nameEn = product.nameEn.toLowerCase();
      final nameNp = product.nameNp.toLowerCase();
      final descEn = product.descriptionEn.toLowerCase();
      final descNp = product.descriptionNp.toLowerCase();
      final categoryEn = (product.categoryNameEn ?? '').toLowerCase();
      final categoryNp = (product.categoryNameNp ?? '').toLowerCase();

      return nameEn.contains(searchTerm) ||
          nameNp.contains(searchTerm) ||
          descEn.contains(searchTerm) ||
          descNp.contains(searchTerm) ||
          categoryEn.contains(searchTerm) ||
          categoryNp.contains(searchTerm);
    }).toList();
  }
}