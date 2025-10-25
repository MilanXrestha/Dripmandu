import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/order_model.dart';
import '../../models/order_statistics_model.dart';
import '../../../../../../../generated/protos/order.pb.dart';

abstract class OrderRemoteDataSource {
  Future<List<OrderModel>> getOrders({String? status});
  Future<OrderModel> getOrderById(String id);
  Future<OrderModel> updateOrderStatus(String id, String status);
  Future<OrderStatisticsModel> getOrderStatistics();
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  OrderRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<List<OrderModel>> getOrders({String? status}) async {
    try {
      

      final queryParameters = <String, dynamic>{};
      if (status != null && status.isNotEmpty) {
        queryParameters['status'] = status;
      }

      final url = '${ApiConstants.baseUrl}${ApiConstants.orders}';

      final response = await _protoClient.getProto<OrderListResponse>(
        url,
        OrderListResponse.fromBuffer,
        queryParameters: queryParameters,
      );

      final orders = response.message.orders.map((pb) =>
          OrderModel.fromProto(pb)
      ).toList();

      
      return orders;
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.orders}',
          queryParameters: status != null ? {'status': status} : null,
        );

        if (response.statusCode == 200) {
          List<dynamic> ordersList;

          if (response.data is List) {
            ordersList = response.data;
          } else if (response.data is Map) {
            if (response.data.containsKey('orders')) {
              ordersList = response.data['orders'];
            } else {
              return [OrderModel.fromJson(response.data)];
            }
          } else {
            return [];
          }

          return ordersList.map((json) => OrderModel.fromJson(json)).toList();
        } else {
          throw ServerException(message: 'Failed to fetch orders');
        }
      } catch (error) {
        throw ServerException(message: error.toString());
      }
    }
  }

  @override
  Future<OrderModel> getOrderById(String id) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.orders}/$id';

      final response = await _protoClient.getProto<Order>(
        url,
        Order.fromBuffer,
      );

      
      return OrderModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.orders}/$id',
        );

        if (response.statusCode == 200) {
          return OrderModel.fromJson(response.data);
        } else {
          throw ServerException(message: 'Failed to fetch order');
        }
      } catch (error) {
        throw ServerException(message: error.toString());
      }
    }
  }

  @override
  Future<OrderModel> updateOrderStatus(String id, String status) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.orders}/$id/status';

      // Create status update request
      final updateRequest = OrderStatusUpdateRequest();
      updateRequest.status = status;

      final response = await _protoClient.putProto<OrderStatusUpdateRequest, Order>(
        url,
        updateRequest,
        Order.fromBuffer,
      );

      
      return OrderModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.patch(
          '${ApiConstants.baseUrl}${ApiConstants.orders}/$id/status',
          data: {'status': status},
        );

        if (response.statusCode == 200) {
          return OrderModel.fromJson(response.data);
        } else {
          throw ServerException(message: 'Failed to update order status');
        }
      } catch (error) {
        throw ServerException(message: error.toString());
      }
    }
  }

  @override
  Future<OrderStatisticsModel> getOrderStatistics() async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.dashboardStats}';

      final response = await _protoClient.getProto<OrderStatistics>(
        url,
        OrderStatistics.fromBuffer,
      );

      
      return OrderStatisticsModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.dashboardStats}',
        );

        if (response.statusCode == 200) {
          return OrderStatisticsModel.fromJson(response.data);
        } else {
          throw ServerException(message: 'Failed to fetch order statistics');
        }
      } catch (error) {
        throw ServerException(message: error.toString());
      }
    }
  }
}