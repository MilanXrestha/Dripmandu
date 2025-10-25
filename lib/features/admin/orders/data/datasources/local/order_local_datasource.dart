import 'dart:typed_data';
import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../../../../core/utils/proto_serializer.dart';
import '../../models/order_model.dart';
import '../../models/order_statistics_model.dart';
import '../../../../../../../generated/protos/order.pb.dart';

abstract class OrderLocalDataSource {
  Future<List<OrderModel>> getCachedOrders();
  Future<void> cacheOrders(List<OrderModel> orders);
  Future<OrderStatisticsModel?> getCachedOrderStatistics();
  Future<void> cacheOrderStatistics(OrderStatisticsModel statistics);
  Future<void> clearCachedOrders();
  bool hasCachedData();
  bool hasStatisticsData();
}

class OrderLocalDataSourceImpl implements OrderLocalDataSource {
  @override
  Future<List<OrderModel>> getCachedOrders() async {
    try {
      

      if (!hasCachedData()) {
        
        return [];
      }

      // Get binary data from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.ordersBoxName,
            (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        
        return [];
      }

      try {
        // Parse the OrderListResponse
        final response = OrderListResponse.fromBuffer(wrapper.data);

        // Convert to models
        final result = response.orders.map((pb) => OrderModel.fromProto(pb)).toList();
        
        return result;
      } catch (e) {
        
        return [];
      }
    } catch (e) {
      
      return [];
    }
  }

  @override
  Future<void> cacheOrders(List<OrderModel> orders) async {
    try {
      

      // Convert models to proto messages
      final protoList = orders.map((order) => order.toProto()).toList();

      // Create container message
      final listResponse = OrderListResponse();
      listResponse.orders.addAll(protoList);

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(listResponse.writeToBuffer());

      // Save as single entity
      await HiveManager.saveSingleEntity(
        HiveManager.ordersBoxName,
        wrapper,
            (wrapper) => wrapper.toJson(),
      );

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<OrderStatisticsModel?> getCachedOrderStatistics() async {
    try {
      

      if (!hasStatisticsData()) {
        
        return null;
      }

      // Get binary data from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.dashboardBoxName,
            (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        
        return null;
      }

      // Deserialize to proto message
      try {
        final statistics = OrderStatistics.fromBuffer(wrapper.data);
        final model = OrderStatisticsModel.fromProto(statistics);
        
        return model;
      } catch (e) {
        
        return null;
      }
    } catch (e) {
      
      return null;
    }
  }

  @override
  Future<void> cacheOrderStatistics(OrderStatisticsModel statistics) async {
    try {
      

      // Convert model to proto message
      final protoStats = statistics.toProto();

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(protoStats.writeToBuffer());

      // Save as single entity
      await HiveManager.saveSingleEntity(
        HiveManager.dashboardBoxName,
        wrapper,
            (wrapper) => wrapper.toJson(),
      );

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<void> clearCachedOrders() async {
    try {
      await HiveManager.clearBox(HiveManager.ordersBoxName);
      
    } catch (e) {
      
    }
  }

  @override
  bool hasCachedData() {
    return HiveManager.hasData(HiveManager.ordersBoxName) &&
        HiveManager.isDataValid(HiveManager.ordersBoxName);
  }

  @override
  bool hasStatisticsData() {
    return HiveManager.hasData(HiveManager.dashboardBoxName) &&
        HiveManager.isDataValid(HiveManager.dashboardBoxName);
  }
}