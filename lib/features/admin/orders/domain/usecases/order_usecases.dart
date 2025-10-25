import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class OrderUseCases {
  final OrderRepository repository;

  OrderUseCases(this.repository);

  /// Get all orders or filtered by status
  Future<List<OrderEntity>> getOrders({String? status}) async {
    return await repository.getOrders(status: status);
  }

  Future<OrderEntity> getOrderById(String id) async {
    return await repository.getOrderById(id);
  }

  Future<OrderEntity> updateOrderStatus(String id, String status) async {
    return await repository.updateOrderStatus(id, status);
  }

  Future<OrderStatisticsEntity> getOrderStatistics() async {
    return await repository.getOrderStatistics();
  }
}