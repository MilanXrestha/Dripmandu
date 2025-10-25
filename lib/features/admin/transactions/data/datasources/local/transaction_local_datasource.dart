import 'dart:typed_data';
import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../../../../core/utils/proto_serializer.dart';
import '../../models/transaction_model.dart';
import '../../../../../../../generated/protos/transaction.pb.dart' as proto;

abstract class TransactionLocalDataSource {
  Future<List<TransactionModel>> getCachedTransactions();
  Future<TransactionListResponseModel> getCachedTransactionListResponse();
  Future<void> cacheTransactions(List<TransactionModel> transactions, int total);
  Future<void> clearCachedTransactions();
  bool hasCachedData();
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  @override
  Future<List<TransactionModel>> getCachedTransactions() async {
    try {
      

      if (!hasCachedData()) {
        
        return [];
      }

      // Get binary data from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.transactionsBoxName,
            (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        
        return [];
      }

      // Use generic deserializer to extract transactions
      final protoResponse = proto.TransactionListResponse.fromBuffer(wrapper.data);

      // Convert to models
      final result = protoResponse.transactions.map((pb) => TransactionModel.fromProto(pb)).toList();
      
      return result;
    } catch (e) {
      
      return [];
    }
  }

  @override
  Future<TransactionListResponseModel> getCachedTransactionListResponse() async {
    try {
      

      if (!hasCachedData()) {
        
        return TransactionListResponseModel(transactions: [], total: 0);
      }

      // Get binary data from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.transactionsBoxName,
            (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        
        return TransactionListResponseModel(transactions: [], total: 0);
      }

      // Decode the protobuf data
      final protoResponse = proto.TransactionListResponse.fromBuffer(wrapper.data);

      return TransactionListResponseModel.fromProto(protoResponse);
    } catch (e) {
      
      return TransactionListResponseModel(transactions: [], total: 0);
    }
  }

  @override
  Future<void> cacheTransactions(List<TransactionModel> transactions, int total) async {
    try {
      

      // Convert models to proto messages
      final protoList = transactions.map((transaction) => transaction.toProto()).toList();

      // Create container message
      final listResponse = proto.TransactionListResponse();
      listResponse.transactions.addAll(protoList);
      listResponse.total = total;

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(listResponse.writeToBuffer());

      // Save as single entity
      await HiveManager.saveSingleEntity(
        HiveManager.transactionsBoxName,
        wrapper,
            (wrapper) => wrapper.toJson(),
      );

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<void> clearCachedTransactions() async {
    try {
      await HiveManager.clearBox(HiveManager.transactionsBoxName);
      
    } catch (e) {
      
    }
  }

  @override
  bool hasCachedData() {
    return HiveManager.hasData(HiveManager.transactionsBoxName) &&
        HiveManager.isDataValid(HiveManager.transactionsBoxName);
  }
}