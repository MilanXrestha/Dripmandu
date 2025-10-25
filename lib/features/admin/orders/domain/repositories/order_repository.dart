import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<List<OrderEntity>> getOrders({String? status});

  Future<OrderEntity> getOrderById(String id);

  Future<OrderEntity> updateOrderStatus(String id, String status);

  Future<OrderStatisticsEntity> getOrderStatistics();
}