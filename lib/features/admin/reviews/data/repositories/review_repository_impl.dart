import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/local/review_local_datasource.dart';
import '../datasources/remote/review_remote_datasource.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource remoteDataSource;
  final ReviewLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ReviewRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<ReviewEntity>> getAllReviews() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final reviews = await remoteDataSource.getAllReviews();
          

          // Cache the data for offline access
          await localDataSource.cacheReviews(reviews);
          return reviews;
        } on ServerException catch (e) {
          

          // If server error, try to get cached data
          final cachedReviews = await localDataSource.getCachedReviews();
          if (cachedReviews.isNotEmpty) {
            
            return cachedReviews;
          }
          throw Exception(e.message);
        }
      } else {
        

        // No internet, get cached data
        final cachedReviews = await localDataSource.getCachedReviews();
        if (cachedReviews.isNotEmpty) {
          
          return cachedReviews;
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      

      // Last resort - try to get any cached data
      try {
        final cachedReviews = await localDataSource.getCachedReviews();
        if (cachedReviews.isNotEmpty) {
          
          return cachedReviews;
        }
      } catch (_) {}

      rethrow;
    }
  }

  @override
  Future<ProductReviewsEntity> getProductReviews(String productId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final productReviews = await remoteDataSource.getProductReviews(productId);
          

          // Cache the data for offline access
          await localDataSource.cacheProductReviews(productId, productReviews);
          return productReviews;
        } on ServerException catch (e) {
          

          // If server error, try to get cached data
          final cachedProductReviews = await localDataSource.getCachedProductReviews(productId);
          if (cachedProductReviews != null) {
            
            return cachedProductReviews;
          }
          throw Exception(e.message);
        }
      } else {
        

        // No internet, get cached data
        final cachedProductReviews = await localDataSource.getCachedProductReviews(productId);
        if (cachedProductReviews != null) {
          
          return cachedProductReviews;
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<ReviewEntity> getReviewById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final review = await remoteDataSource.getReviewById(id);
        return review;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<bool> deleteReview(String id) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.deleteReview(id);
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<ReviewStatisticsEntity> getReviewStatistics() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final statistics = await remoteDataSource.getReviewStatistics();
          

          // Cache the statistics for offline access
          await localDataSource.cacheReviewStatistics(statistics);
          return statistics;
        } on ServerException catch (e) {
          

          // If server error, try to get cached data
          final cachedStatistics = await localDataSource.getCachedReviewStatistics();
          if (cachedStatistics != null) {
            
            return cachedStatistics;
          }
          throw Exception(e.message);
        }
      } else {
        

        // No internet, get cached data
        final cachedStatistics = await localDataSource.getCachedReviewStatistics();
        if (cachedStatistics != null) {
          
          return cachedStatistics;
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<ReviewEntity> createReview({
    required String productId,
    required int rating,
    required String commentEn,
    String? commentNp,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final review = await remoteDataSource.createReview(
          productId: productId,
          rating: rating,
          commentEn: commentEn,
          commentNp: commentNp,
        );
        return review;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }
}