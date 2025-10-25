import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/product_model.dart';
import '../../../../../../../generated/protos/product.pb.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts({int? limit, int? offset});
  Future<ProductModel> getProductById(String id);
  Future<ProductModel> createProduct(ProductModel product);
  Future<ProductModel> updateProduct(ProductModel product);
  Future<bool> deleteProduct(String id);
  Future<List<ProductModel>> searchProducts(String query);
  Future<List<ProductModel>> getProductsByCategory(String categoryId);

  // NEW METHODS
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10});
  Future<List<ProductModel>> getNewArrivalProducts({int limit = 10});
  Future<List<ProductModel>> getTopRatedProducts({int limit = 10});
  Future<List<ProductModel>> getBestDealProducts({int limit = 10});
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  ProductRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<List<ProductModel>> getProducts({int? limit, int? offset}) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.products}';
      final queryParams = <String, dynamic>{};
      if (limit != null) queryParams['limit'] = limit;
      if (offset != null) queryParams['offset'] = offset;

      final response = await _protoClient.getProto<ProductListResponse>(
        url,
        ProductListResponse.fromBuffer,
        queryParameters: queryParams,
      );

      final products = response.message.products
          .map((pb) => ProductModel.fromProto(pb))
          .toList();

      
      return products;
    } catch (e) {
      

      // Fallback to JSON format if protobuf fails
      
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.products}',
          queryParameters: limit != null ? {'limit': limit, 'offset': offset ?? 0} : null,
        );

        if (response.statusCode == 200) {
          List<dynamic> productsList;

          if (response.data is List) {
            productsList = response.data;
          } else if (response.data is Map) {
            if (response.data.containsKey('products')) {
              productsList = response.data['products'];
            } else if (response.data.containsKey('data')) {
              productsList = response.data['data'];
            } else {
              productsList = [];
            }
          } else {
            productsList = [];
          }

          return productsList.map((json) => ProductModel.fromJson(json)).toList();
        } else {
          throw ServerException(
            message: 'Failed to fetch products. Status: ${response.statusCode}',
          );
        }
      } catch (fallbackError) {
        
        throw ServerException(message: 'Error fetching products: $fallbackError');
      }
    }
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.products}/$id';

      final response = await _protoClient.getProto<Product>(
        url,
        Product.fromBuffer,
      );

      return ProductModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get('${ApiConstants.baseUrl}${ApiConstants.products}/$id');

        if (response.statusCode == 200) {
          return ProductModel.fromJson(response.data);
        } else {
          throw ServerException(
            message: 'Failed to fetch product. Status: ${response.statusCode}',
          );
        }
      } catch (fallbackError) {
        throw ServerException(message: 'Error fetching product by ID: $fallbackError');
      }
    }
  }

  @override
  Future<ProductModel> createProduct(ProductModel product) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.products}';
      final protoProduct = product.toProto();

      final response = await _protoClient.postProto<Product, Product>(
        url,
        protoProduct,
        Product.fromBuffer,
      );

      
      return ProductModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final data = product.toApiJson();
        final response = await dio.post(
          '${ApiConstants.baseUrl}${ApiConstants.products}',
          data: data,
        );

        if (response.statusCode == 201 || response.statusCode == 200) {
          return ProductModel.fromJson(response.data);
        } else {
          throw ServerException(
            message: 'Failed to create product. Status: ${response.statusCode}',
          );
        }
      } catch (fallbackError) {
        throw ServerException(message: 'Error creating product: $fallbackError');
      }
    }
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.products}/${product.id}';
      final protoProduct = product.toProto();

      final response = await _protoClient.putProto<Product, Product>(
        url,
        protoProduct,
        Product.fromBuffer,
      );

      
      return ProductModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final data = product.toApiJson();
        final response = await dio.put(
          '${ApiConstants.baseUrl}${ApiConstants.products}/${product.id}',
          data: data,
        );

        if (response.statusCode == 200) {
          return ProductModel.fromJson(response.data);
        } else {
          throw ServerException(
            message: 'Failed to update product. Status: ${response.statusCode}',
          );
        }
      } catch (fallbackError) {
        throw ServerException(message: 'Error updating product: $fallbackError');
      }
    }
  }

  @override
  Future<bool> deleteProduct(String id) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.products}/$id';

      final success = await _protoClient.deleteProto(url);

      
      return success;
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.delete('${ApiConstants.baseUrl}${ApiConstants.products}/$id');

        return response.statusCode == 200 || response.statusCode == 204;
      } catch (fallbackError) {
        throw ServerException(message: 'Error deleting product: $fallbackError');
      }
    }
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.products}/search';

      // Create search request
      final searchRequest = ProductSearchRequest();
      searchRequest.query = query;
      searchRequest.limit = 20;

      final response = await _protoClient.postProto<ProductSearchRequest, ProductListResponse>(
        url,
        searchRequest,
        ProductListResponse.fromBuffer,
      );

      final products = response.message.products
          .map((pb) => ProductModel.fromProto(pb))
          .toList();

      
      return products;
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.products}/search',
          queryParameters: {'query': query},
        );

        if (response.statusCode == 200) {
          List<dynamic> productsList;

          if (response.data is List) {
            productsList = response.data;
          } else if (response.data is Map) {
            if (response.data.containsKey('products')) {
              productsList = response.data['products'];
            } else if (response.data.containsKey('data')) {
              productsList = response.data['data'];
            } else {
              productsList = [];
            }
          } else {
            productsList = [];
          }

          return productsList.map((json) => ProductModel.fromJson(json)).toList();
        } else {
          throw ServerException(
            message: 'Failed to search products. Status: ${response.statusCode}',
          );
        }
      } catch (fallbackError) {
        throw ServerException(message: 'Error searching products: $fallbackError');
      }
    }
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.products}';

      final response = await _protoClient.getProto<ProductListResponse>(
        url,
        ProductListResponse.fromBuffer,
        queryParameters: {'category_id': categoryId},
      );

      final products = response.message.products
          .map((pb) => ProductModel.fromProto(pb))
          .toList();

      
      return products;
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.products}',
          queryParameters: {'category_id': categoryId},
        );

        if (response.statusCode == 200) {
          List<dynamic> productsList;

          if (response.data is List) {
            productsList = response.data;
          } else if (response.data is Map) {
            if (response.data.containsKey('products')) {
              productsList = response.data['products'];
            } else if (response.data.containsKey('data')) {
              productsList = response.data['data'];
            } else {
              productsList = [];
            }
          } else {
            productsList = [];
          }

          return productsList.map((json) => ProductModel.fromJson(json)).toList();
        } else {
          throw ServerException(
            message: 'Failed to fetch products by category. Status: ${response.statusCode}',
          );
        }
      } catch (fallbackError) {
        throw ServerException(message: 'Error fetching products by category: $fallbackError');
      }
    }
  }

  // ========================================
  // NEW METHODS - FEATURED PRODUCTS
  // ========================================

  @override
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.products}/featured';

      final response = await _protoClient.getProto<ProductListResponse>(
        url,
        ProductListResponse.fromBuffer,
        queryParameters: {'limit': limit},
      );

      final products = response.message.products
          .map((pb) => ProductModel.fromProto(pb))
          .toList();

      
      return products;
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.products}/featured',
          queryParameters: {'limit': limit},
        );

        if (response.statusCode == 200) {
          // CRITICAL: Extract the "products" array
          final Map<String, dynamic> jsonData = response.data as Map<String, dynamic>;
          final List<dynamic> productsList = jsonData['products'] ?? [];

          

          // Map each product and log review stats
          final products = productsList.map((json) {
            
            return ProductModel.fromJson(json);
          }).toList();

          return products;
        } else {
          throw ServerException(
            message: 'Failed to fetch featured products. Status: ${response.statusCode}',
          );
        }
      } catch (fallbackError) {
        
        throw ServerException(message: 'Error fetching featured products: $fallbackError');
      }
    }
  }

  @override
  Future<List<ProductModel>> getNewArrivalProducts({int limit = 10}) async {
    try {
      

      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.products}/new-arrivals',
        queryParameters: {'limit': limit},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = response.data as Map<String, dynamic>;
        final List<dynamic> productsList = jsonData['products'] ?? [];

        

        return productsList
            .map((json) => ProductModel.fromJson(json))
            .toList();
      } else {
        throw ServerException(
          message: 'Failed to fetch new arrivals. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      
      throw ServerException(message: 'Error fetching new arrivals: $e');
    }
  }

  @override
  Future<List<ProductModel>> getTopRatedProducts({int limit = 10}) async {
    try {
      

      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.products}/top-rated',
        queryParameters: {'limit': limit},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = response.data as Map<String, dynamic>;
        final List<dynamic> productsList = jsonData['products'] ?? [];

        

        return productsList
            .map((json) => ProductModel.fromJson(json))
            .toList();
      } else {
        throw ServerException(
          message: 'Failed to fetch top rated products. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      
      throw ServerException(message: 'Error fetching top rated products: $e');
    }
  }

  @override
  Future<List<ProductModel>> getBestDealProducts({int limit = 10}) async {
    try {
      

      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.products}/best-deals',
        queryParameters: {'limit': limit},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = response.data as Map<String, dynamic>;
        final List<dynamic> productsList = jsonData['products'] ?? [];

        

        return productsList
            .map((json) => ProductModel.fromJson(json))
            .toList();
      } else {
        throw ServerException(
          message: 'Failed to fetch best deals. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      
      throw ServerException(message: 'Error fetching best deals: $e');
    }
  }
}