import 'package:dio/dio.dart';
import '../../../../../core/constants/api_constants.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../admin/orders/data/models/order_model.dart';
import '../../../../admin/orders/domain/entities/order_entity.dart';
import '../../../../admin/orders/domain/repositories/order_repository.dart';

class CustomerOrderRepository implements OrderRepository {
  final Dio dio;

  CustomerOrderRepository({required this.dio});

  @override
  Future<List<OrderEntity>> getOrders({String? status}) async {
    // For customers, this returns their own orders
    final orders = await getUserOrders();

    if (status != null && status.isNotEmpty) {
      return orders.where((order) =>
      order.orderStatus.toLowerCase() == status.toLowerCase()
      ).toList();
    }

    return orders;
  }

  Future<List<OrderEntity>> getUserOrders() async {
    try {
      

      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.orders}/my-orders',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        

        final List<dynamic> ordersList;

        if (response.data is List) {
          ordersList = response.data;
        } else if (response.data is Map && response.data.containsKey('orders')) {
          ordersList = response.data['orders'];
        } else {
          
          return [];
        }

        final orders = ordersList
            .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
            .toList();

        
        return orders;
      } else {
        throw ServerException(message: 'Failed to fetch orders');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to fetch orders',
      );
    } catch (e) {
      
      throw ServerException(message: 'Error fetching orders: $e');
    }
  }

  @override
  Future<OrderEntity> getOrderById(String id) async {
    try {
      

      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.orders}/$id',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        

        final orderData = response.data;
        final order = OrderModel.fromJson(orderData as Map<String, dynamic>);

        
        return order;
      } else {
        throw ServerException(message: 'Failed to fetch order details');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data?['message'] ?? 'Failed to fetch order details',
      );
    } catch (e) {
      
      throw ServerException(message: 'Error fetching order details: $e');
    }
  }

  @override
  Future<OrderEntity> updateOrderStatus(String id, String status) async {
    // Customers cannot update order status
    throw UnsupportedError('Customers cannot update order status');
  }

  @override
  Future<OrderStatisticsEntity> getOrderStatistics() async {
    // Customers don't need order statistics
    throw UnsupportedError('Order statistics not available for customers');
  }
}