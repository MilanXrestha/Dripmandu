import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/review_model.dart';
import '../../../../../../../generated/protos/review.pb.dart';

abstract class ReviewRemoteDataSource {
  Future<List<ReviewModel>> getAllReviews();
  Future<ProductReviewsModel> getProductReviews(String productId);
  Future<ReviewModel> getReviewById(String id);
  Future<bool> deleteReview(String id);
  Future<ReviewStatisticsModel> getReviewStatistics();
  Future<ReviewModel> createReview({
    required String productId,
    required int rating,
    required String commentEn,
    String? commentNp,
  });
}

class ReviewRemoteDataSourceImpl implements ReviewRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  ReviewRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<List<ReviewModel>> getAllReviews() async {
    try {
      
      
      
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.reviews}';
      

      final response = await _protoClient.getProto<ReviewListResponse>(
        url,
        ReviewListResponse.fromBuffer,
      );

      
      
      

      final reviews = response.message.reviews.map((pb) {
        // DEBUG LOGGING - Check what fields are populated
        
        
        
        
        
        
        
        
        
        

        return ReviewModel.fromProto(pb);
      }).toList();

      
      

      // DEBUG: Log the parsed models
      for (var review in reviews) {
        
        
        
        
      }
      

      return reviews;
    } catch (e) {
      
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.reviews}',
        );

        
        

        if (response.statusCode == 200) {
          List<dynamic> reviewsList;

          if (response.data is List) {
            reviewsList = response.data;
          } else if (response.data is Map) {
            if (response.data.containsKey('reviews')) {
              reviewsList = response.data['reviews'];
            } else {
              return [ReviewModel.fromJson(response.data)];
            }
          } else {
            return [];
          }

          final reviews = reviewsList.map((json) {
            
            return ReviewModel.fromJson(json);
          }).toList();

          
          for (var review in reviews) {
            
            
            
          }

          return reviews;
        } else {
          throw ServerException(message: 'Failed to fetch reviews');
        }
      } catch (error) {
        
        throw ServerException(message: error.toString());
      }
    }
  }

  @override
  Future<ProductReviewsModel> getProductReviews(String productId) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.reviews}/product/$productId';

      final response = await _protoClient.getProto<ProductReviewsResponse>(
        url,
        ProductReviewsResponse.fromBuffer,
      );

      

      // DEBUG: Log review comments
      for (var review in response.message.reviews) {
        
        
        
        
      }

      return ProductReviewsModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.reviews}/product/$productId',
        );

        if (response.statusCode == 200) {
          return ProductReviewsModel.fromJson(response.data);
        } else {
          throw ServerException(message: 'Failed to fetch product reviews');
        }
      } catch (error) {
        throw ServerException(message: error.toString());
      }
    }
  }

  @override
  Future<ReviewModel> getReviewById(String id) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.reviews}/$id';

      final response = await _protoClient.getProto<Review>(
        url,
        Review.fromBuffer,
      );

      
      
      
      
      

      return ReviewModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.reviews}/$id',
        );

        if (response.statusCode == 200) {
          return ReviewModel.fromJson(response.data);
        } else {
          throw ServerException(message: 'Failed to fetch review');
        }
      } catch (error) {
        throw ServerException(message: error.toString());
      }
    }
  }

  @override
  Future<bool> deleteReview(String id) async {
    try {
      final response = await dio.delete(
        '${ApiConstants.baseUrl}${ApiConstants.reviews}/$id',
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        throw ServerException(message: 'Failed to delete review');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to delete review');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ReviewStatisticsModel> getReviewStatistics() async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.reviews}/statistics';

      final response = await _protoClient.getProto<ReviewStatistics>(
        url,
        ReviewStatistics.fromBuffer,
      );

      
      return ReviewStatisticsModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.reviews}/statistics',
        );

        if (response.statusCode == 200) {
          return ReviewStatisticsModel.fromJson(response.data);
        } else {
          throw ServerException(message: 'Failed to fetch review statistics');
        }
      } catch (error) {
        throw ServerException(message: error.toString());
      }
    }
  }

  @override
  Future<ReviewModel> createReview({
    required String productId,
    required int rating,
    required String commentEn,
    String? commentNp,
  }) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.reviews}';

      final response = await dio.post(
        url,
        data: {
          'product_id': productId,
          'rating': rating,
          'comment_en': commentEn,
          'comment_np': commentNp ?? commentEn,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        
        return ReviewModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to create review');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to create review',
      );
    } catch (e) {
      
      throw ServerException(message: e.toString());
    }
  }
}