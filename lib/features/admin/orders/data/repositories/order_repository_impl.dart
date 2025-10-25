import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/local/order_local_datasource.dart';
import '../datasources/remote/order_remote_datasource.dart';
import '../models/order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource remoteDataSource;
  final OrderLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  OrderRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<OrderEntity>> getOrders({String? status}) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final orders = await remoteDataSource.getOrders(status: status);
          

          // Cache the data for offline access
          await localDataSource.cacheOrders(orders);
          return orders;
        } on ServerException catch (e) {
          

          // If server error, try to get cached data
          final cachedOrders = await localDataSource.getCachedOrders();
          if (cachedOrders.isNotEmpty) {
            
            return cachedOrders;
          }
          throw Exception(e.message);
        }
      } else {
        

        // No internet, get cached data
        final cachedOrders = await localDataSource.getCachedOrders();
        if (cachedOrders.isNotEmpty) {
          
          return cachedOrders;
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      

      // Last resort - try to get any cached data
      try {
        final cachedOrders = await localDataSource.getCachedOrders();
        if (cachedOrders.isNotEmpty) {
          
          return cachedOrders;
        }
      } catch (_) {}

      rethrow;
    }
  }

  @override
  Future<OrderEntity> getOrderById(String id) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final order = await remoteDataSource.getOrderById(id);
          return order;
        } on ServerException catch (e) {
          

          // Try to find in cached data
          final cachedOrders = await localDataSource.getCachedOrders();
          try {
            final order = cachedOrders.firstWhere((order) => order.id == id);
            return order;
          } catch (_) {
            throw Exception(e.message);
          }
        }
      } else {
        

        // Try to find in cached data
        final cachedOrders = await localDataSource.getCachedOrders();
        try {
          final order = cachedOrders.firstWhere((order) => order.id == id);
          return order;
        } catch (_) {
          throw Exception('No internet connection and order not found in cache');
        }
      }
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<OrderEntity> updateOrderStatus(String id, String status) async {
    if (await networkInfo.isConnected) {
      try {
        final updatedOrder = await remoteDataSource.updateOrderStatus(id, status);
        

        // Update cache with the updated order
        final cachedOrders = await localDataSource.getCachedOrders();
        final index = cachedOrders.indexWhere((order) => order.id == id);
        if (index != -1) {
          cachedOrders[index] = updatedOrder;
          await localDataSource.cacheOrders(cachedOrders);
        }

        return updatedOrder;
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<OrderStatisticsEntity> getOrderStatistics() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final statistics = await remoteDataSource.getOrderStatistics();
          

          // Cache the statistics for offline access
          await localDataSource.cacheOrderStatistics(statistics);
          return statistics;
        } on ServerException catch (e) {
          

          // If server error, try to get cached data
          final cachedStatistics = await localDataSource.getCachedOrderStatistics();
          if (cachedStatistics != null) {
            
            return cachedStatistics;
          }
          throw Exception(e.message);
        }
      } else {
        

        // No internet, get cached data
        final cachedStatistics = await localDataSource.getCachedOrderStatistics();
        if (cachedStatistics != null) {
          
          return cachedStatistics;
        }
        throw Exception('No internet connection and no cached data available');
      }
    } catch (e) {
      
      rethrow;
    }
  }
}