import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/constants/app_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/category_model.dart';
import '../../../../../../../generated/protos/category.pb.dart';

/// Abstract interface for remote data source operations related to categories.
abstract class CategoryRemoteDataSource {
  /// Retrieves a list of all categories.
  Future<List<CategoryModel>> getCategories();

  /// Retrieves a single category by its ID.
  Future<CategoryModel> getCategoryById(String id);

  /// Creates a new category.
  Future<CategoryModel> createCategory(CategoryModel category);

  /// Updates an existing category.
  Future<CategoryModel> updateCategory(CategoryModel category);

  /// Deletes a category by its ID.
  Future<bool> deleteCategory(String id);
}

/// Implementation of [CategoryRemoteDataSource] using Dio for HTTP requests
/// and Protocol Buffers for data serialization.
class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  CategoryRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  /// Logs detailed information about the HTTP request for debugging purposes.
  Future<void> _logRequestDetails(String endpoint, String operation) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.prefsAuthTokenKey);

      // Log request details for debugging.
    } catch (e) {
      // Log any errors encountered during request detail logging.
    }
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    const endpoint = '/api/categories';
    await _logRequestDetails(endpoint, 'GET');

    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.categories}';

      // Attempt to fetch categories using Protocol Buffers.
      try {
        final response = await _protoClient.getProto<CategoryListResponse>(
          url,
          CategoryListResponse.fromBuffer,
        );

        final categories = response.message.categories
            .map((pb) => CategoryModel.fromProto(pb))
            .toList();

        return categories;
      } catch (protoError) {
        // Fallback to JSON if Protocol Buffer request fails.
        final response = await dio.get(endpoint);

        if (response.statusCode == 200) {
          List<dynamic> categoriesList;

          // Handle different response formats.
          if (response.data is List) {
            categoriesList = response.data;
          } else if (response.data is Map) {
            if (response.data.containsKey('categories')) {
              categoriesList = response.data['categories'];
            } else if (response.data.containsKey('data')) {
              categoriesList = response.data['data'];
            } else if (response.data.containsKey('results')) {
              categoriesList = response.data['results'];
            } else {
              return [CategoryModel.fromJson(response.data)];
            }
          } else {
            throw ServerException(message: 'Unexpected response format');
          }

          return categoriesList
              .map((json) => CategoryModel.fromJson(json))
              .toList();
        } else {
          throw ServerException(
            message:
                'Failed to fetch categories. Status: ${response.statusCode}',
          );
        }
      }
    } on DioException catch (e) {
      // Handle HTTP-specific errors.
      if (e.response?.statusCode == 401) {
        throw ServerException(
          message: 'Authentication failed. Please login again.',
        );
      } else if (e.response?.statusCode == 403) {
        throw ServerException(
          message: 'Access denied. Admin privileges required.',
        );
      } else if (e.response?.statusCode == 404) {
        throw ServerException(message: 'Categories endpoint not found.');
      } else {
        throw ServerException(
          message:
              e.response?.data?['message'] ??
              e.message ??
              'Network error occurred',
        );
      }
    } catch (e) {
      // Handle general errors during category retrieval.
      throw ServerException(message: 'Error fetching categories: $e');
    }
  }

  @override
  Future<CategoryModel> getCategoryById(String id) async {
    final endpoint = '/api/categories/$id';
    await _logRequestDetails(endpoint, 'GET BY ID');

    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.categories}/$id';

      // Attempt to fetch category using Protocol Buffers.
      try {
        final response = await _protoClient.getProto<Category>(
          url,
          Category.fromBuffer,
        );

        return CategoryModel.fromProto(response.message);
      } catch (protoError) {
        // Fallback to JSON if Protocol Buffer request fails.
        final response = await dio.get(endpoint);

        if (response.statusCode == 200) {
          final data = response.data is Map && response.data.containsKey('data')
              ? response.data['data']
              : response.data;
          return CategoryModel.fromJson(data);
        } else {
          throw ServerException(
            message: 'Failed to fetch category. Status: ${response.statusCode}',
          );
        }
      }
    } on DioException catch (e) {
      // Handle HTTP-specific errors for fetching a single category.
      if (e.response?.statusCode == 401) {
        throw ServerException(
          message: 'Authentication failed. Please login again.',
        );
      } else if (e.response?.statusCode == 404) {
        throw ServerException(message: 'Category not found.');
      } else {
        throw ServerException(
          message:
              e.response?.data?['message'] ??
              e.message ??
              'Failed to fetch category',
        );
      }
    } catch (e) {
      // Handle general errors during category retrieval by ID.
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<CategoryModel> createCategory(CategoryModel category) async {
    const endpoint = '/api/categories';
    await _logRequestDetails(endpoint, 'CREATE');

    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.categories}';
      final protoCategory = category.toProto();

      // Attempt to create category using Protocol Buffers.
      try {
        final response = await _protoClient.postProto<Category, Category>(
          url,
          protoCategory,
          Category.fromBuffer,
        );

        return CategoryModel.fromProto(response.message);
      } catch (protoError) {
        // Fallback to JSON if Protocol Buffer request fails.
        final data = {
          'name_en': category.nameEn,
          'name_np': category.nameNp,
          'description_en': category.descriptionEn,
          'description_np': category.descriptionNp,
          'image_url': category.imageUrl,
        };

        final response = await dio.post(endpoint, data: data);

        if (response.statusCode == 201 || response.statusCode == 200) {
          final responseData =
              response.data is Map && response.data.containsKey('data')
              ? response.data['data']
              : response.data;
          return CategoryModel.fromJson(responseData);
        } else {
          throw ServerException(
            message:
                'Failed to create category. Status: ${response.statusCode}',
          );
        }
      }
    } on DioException catch (e) {
      // Handle HTTP-specific errors for creating a category.
      if (e.response?.statusCode == 401) {
        throw ServerException(
          message: 'Authentication failed. Please login again.',
        );
      } else if (e.response?.statusCode == 400) {
        throw ServerException(
          message: e.response?.data?['message'] ?? 'Invalid category data.',
        );
      } else {
        throw ServerException(
          message:
              e.response?.data?['message'] ??
              e.message ??
              'Failed to create category',
        );
      }
    } catch (e) {
      // Handle general errors during category creation.
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<CategoryModel> updateCategory(CategoryModel category) async {
    final endpoint = '/api/categories/${category.id}';
    await _logRequestDetails(endpoint, 'UPDATE');

    try {
      final url =
          '${ApiConstants.baseUrl}${ApiConstants.categories}/${category.id}';
      final protoCategory = category.toProto();

      // Attempt to update category using Protocol Buffers.
      try {
        final response = await _protoClient.putProto<Category, Category>(
          url,
          protoCategory,
          Category.fromBuffer,
        );

        return CategoryModel.fromProto(response.message);
      } catch (protoError) {
        // Fallback to JSON if Protocol Buffer request fails.
        final data = {
          'name_en': category.nameEn,
          'name_np': category.nameNp,
          'description_en': category.descriptionEn,
          'description_np': category.descriptionNp,
          'image_url': category.imageUrl,
        };

        final response = await dio.put(endpoint, data: data);

        if (response.statusCode == 200) {
          final responseData =
              response.data is Map && response.data.containsKey('data')
              ? response.data['data']
              : response.data;
          return CategoryModel.fromJson(responseData);
        } else {
          throw ServerException(
            message:
                'Failed to update category. Status: ${response.statusCode}',
          );
        }
      }
    } on DioException catch (e) {
      // Handle HTTP-specific errors for updating a category.
      if (e.response?.statusCode == 401) {
        throw ServerException(
          message: 'Authentication failed. Please login again.',
        );
      } else if (e.response?.statusCode == 404) {
        throw ServerException(message: 'Category not found.');
      } else if (e.response?.statusCode == 400) {
        throw ServerException(
          message: e.response?.data?['message'] ?? 'Invalid category data.',
        );
      } else {
        throw ServerException(
          message:
              e.response?.data?['message'] ??
              e.message ??
              'Failed to update category',
        );
      }
    } catch (e) {
      // Handle general errors during category update.
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> deleteCategory(String id) async {
    final endpoint = '/api/categories/$id';
    await _logRequestDetails(endpoint, 'DELETE');

    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.categories}/$id';

      // Attempt to delete category using Protocol Buffers.
      try {
        final success = await _protoClient.deleteProto(url);
        return success;
      } catch (protoError) {
        // Fallback to JSON if Protocol Buffer request fails.
        final response = await dio.delete(endpoint);

        if (response.statusCode == 200 || response.statusCode == 204) {
          return true;
        } else {
          throw ServerException(
            message:
                'Failed to delete category. Status: ${response.statusCode}',
          );
        }
      }
    } on DioException catch (e) {
      // Handle HTTP-specific errors for deleting a category.
      if (e.response?.statusCode == 401) {
        throw ServerException(
          message: 'Authentication failed. Please login again.',
        );
      } else if (e.response?.statusCode == 404) {
        throw ServerException(message: 'Category not found.');
      } else if (e.response?.statusCode == 400) {
        throw ServerException(
          message: e.response?.data?['message'] ?? 'Cannot delete category.',
        );
      } else {
        throw ServerException(
          message:
              e.response?.data?['message'] ??
              e.message ??
              'Failed to delete category',
        );
      }
    } catch (e) {
      // Handle general errors during category deletion.
      throw ServerException(message: e.toString());
    }
  }
}
