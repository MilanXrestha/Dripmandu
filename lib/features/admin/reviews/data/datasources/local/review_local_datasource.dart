import 'dart:typed_data';
import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../../../../core/utils/proto_serializer.dart';
import '../../models/review_model.dart';
import '../../../../../../../generated/protos/review.pb.dart';

abstract class ReviewLocalDataSource {
  Future<List<ReviewModel>> getCachedReviews();
  Future<void> cacheReviews(List<ReviewModel> reviews);
  Future<ReviewStatisticsModel?> getCachedReviewStatistics();
  Future<void> cacheReviewStatistics(ReviewStatisticsModel statistics);
  Future<ProductReviewsModel?> getCachedProductReviews(String productId);
  Future<void> cacheProductReviews(String productId, ProductReviewsModel productReviews);
  Future<void> clearCachedReviews();
  bool hasCachedData();
  bool hasStatisticsData();
  bool hasProductReviewsData(String productId);
}

class ReviewLocalDataSourceImpl implements ReviewLocalDataSource {
  @override
  Future<List<ReviewModel>> getCachedReviews() async {
    try {
      

      if (!hasCachedData()) {
        
        return [];
      }

      // Get binary data from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.reviewsBoxName,
            (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        
        return [];
      }

      try {
        // Parse the ReviewListResponse
        final response = ReviewListResponse.fromBuffer(wrapper.data);

        // ADD: Debug log the proto messages before conversion
        
        
        
        

        for (var pb in response.reviews) {
          
          
          
          
          
          
          
          
          
          
        }
        

        // Convert to models
        final result = response.reviews.map((pb) {
          final model = ReviewModel.fromProto(pb);

          // ADD: Debug log the converted models
          
          
          
          

          return model;
        }).toList();

        
        return result;
      } catch (e) {
        
        return [];
      }
    } catch (e) {
      
      return [];
    }
  }

  @override
  Future<void> cacheReviews(List<ReviewModel> reviews) async {
    try {
      

      // ADD: Debug what we're caching
      for (var review in reviews) {
        
        
        
      }

      // Convert models to proto messages
      final protoList = reviews.map((review) => review.toProto()).toList();

      // Create container message
      final listResponse = ReviewListResponse();
      listResponse.reviews.addAll(protoList);

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(listResponse.writeToBuffer());

      // Save as single entity
      await HiveManager.saveSingleEntity(
        HiveManager.reviewsBoxName,
        wrapper,
            (wrapper) => wrapper.toJson(),
      );

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<ReviewStatisticsModel?> getCachedReviewStatistics() async {
    try {
      

      if (!hasStatisticsData()) {
        
        return null;
      }

      // Get binary data from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.reviewStatsBoxName,
            (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        
        return null;
      }

      // Deserialize to proto message
      try {
        final statistics = ReviewStatistics.fromBuffer(wrapper.data);
        final model = ReviewStatisticsModel.fromProto(statistics);
        
        return model;
      } catch (e) {
        
        return null;
      }
    } catch (e) {
      
      return null;
    }
  }

  @override
  Future<void> cacheReviewStatistics(ReviewStatisticsModel statistics) async {
    try {
      

      // Convert model to proto message
      final protoStats = statistics.toProto();

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(protoStats.writeToBuffer());

      // Save as single entity
      await HiveManager.saveSingleEntity(
        HiveManager.reviewStatsBoxName,
        wrapper,
            (wrapper) => wrapper.toJson(),
      );

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<ProductReviewsModel?> getCachedProductReviews(String productId) async {
    try {
      

      if (!hasProductReviewsData(productId)) {
        
        return null;
      }

      final cacheKey = 'product_reviews_$productId';
      final cachedData = HiveManager.getSetting<Map<String, dynamic>>(cacheKey);

      if (cachedData == null) {
        
        return null;
      }

      try {
        // Convert map back to wrapper
        final wrapper = ProtoBufferWrapper.fromJson(cachedData);
        final response = ProductReviewsResponse.fromBuffer(wrapper.data);
        final model = ProductReviewsModel.fromProto(response);
        
        return model;
      } catch (e) {
        
        return null;
      }
    } catch (e) {
      
      return null;
    }
  }

  @override
  Future<void> cacheProductReviews(String productId, ProductReviewsModel productReviews) async {
    try {
      

      // Convert model to proto message
      final protoResponse = productReviews.toProto();

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(protoResponse.writeToBuffer());

      // Save to settings box with structured key
      final cacheKey = 'product_reviews_$productId';
      await HiveManager.saveSetting(cacheKey, wrapper.toJson());

      // Save timestamp
      await HiveManager.saveTimestamp(cacheKey);

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<void> clearCachedReviews() async {
    try {
      await HiveManager.clearBox(HiveManager.reviewsBoxName);
      
    } catch (e) {
      
    }
  }

  @override
  bool hasCachedData() {
    return HiveManager.hasData(HiveManager.reviewsBoxName) &&
        HiveManager.isDataValid(HiveManager.reviewsBoxName);
  }

  @override
  bool hasStatisticsData() {
    return HiveManager.hasData(HiveManager.reviewStatsBoxName) &&
        HiveManager.isDataValid(HiveManager.reviewStatsBoxName);
  }

  @override
  bool hasProductReviewsData(String productId) {
    final cacheKey = 'product_reviews_$productId';
    final hasData = HiveManager.getSetting<Map<String, dynamic>>(cacheKey) != null;
    final isValid = HiveManager.isDataValid(cacheKey);
    return hasData && isValid;
  }
}