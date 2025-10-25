import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/transaction_model.dart';
import '../../../../../../../generated/protos/transaction.pb.dart' as proto;

abstract class TransactionRemoteDataSource {
  Future<TransactionListResponseModel> getTransactions({int page = 1, int limit = 20});
  Future<TransactionModel> getTransactionById(String id);
  Future<List<TransactionModel>> getTransactionsByOrderId(String orderId);
  Future<List<TransactionModel>> getTransactionsByUserId(String userId);
}

class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  TransactionRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<TransactionListResponseModel> getTransactions({int page = 1, int limit = 20}) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.transactions}';

      // Check if the client supports Protocol Buffers
      if (dio.options.headers['Accept'] == 'application/x-protobuf') {
        try {
          final response = await _protoClient.getProto<proto.TransactionListResponse>(
            url,
            proto.TransactionListResponse.fromBuffer,
            queryParameters: {
              'page': page,
              'limit': limit,
            },
          );

          return TransactionListResponseModel.fromProto(response.message);
        } catch (e) {
          
        }
      }

      // Fallback to JSON
      final response = await dio.get(
        url,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        return TransactionListResponseModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to fetch transactions');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to fetch transactions');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<TransactionModel> getTransactionById(String id) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.transactions}/$id';

      // Check if the client supports Protocol Buffers
      if (dio.options.headers['Accept'] == 'application/x-protobuf') {
        try {
          final response = await _protoClient.getProto<proto.Transaction>(
            url,
            proto.Transaction.fromBuffer,
          );

          return TransactionModel.fromProto(response.message);
        } catch (e) {
          
        }
      }

      // Fallback to JSON
      final response = await dio.get(url);

      if (response.statusCode == 200) {
        return TransactionModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to fetch transaction');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to fetch transaction');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<TransactionModel>> getTransactionsByOrderId(String orderId) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.transactions}';

      // Check if the client supports Protocol Buffers
      if (dio.options.headers['Accept'] == 'application/x-protobuf') {
        try {
          final response = await _protoClient.getProto<proto.TransactionListResponse>(
            url,
            proto.TransactionListResponse.fromBuffer,
            queryParameters: {'order_id': orderId},
          );

          return response.message.transactions
              .map((pb) => TransactionModel.fromProto(pb))
              .toList();
        } catch (e) {
          
        }
      }

      // Fallback to JSON
      final response = await dio.get(
        url,
        queryParameters: {'order_id': orderId},
      );

      if (response.statusCode == 200) {
        final List<dynamic> transactionsList = response.data['transactions'];
        return transactionsList
            .map((json) => TransactionModel.fromJson(json))
            .toList();
      } else {
        throw ServerException(message: 'Failed to fetch transactions for order');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to fetch transactions for order');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<TransactionModel>> getTransactionsByUserId(String userId) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.transactions}';

      // Check if the client supports Protocol Buffers
      if (dio.options.headers['Accept'] == 'application/x-protobuf') {
        try {
          final response = await _protoClient.getProto<proto.TransactionListResponse>(
            url,
            proto.TransactionListResponse.fromBuffer,
            queryParameters: {'user_id': userId},
          );

          return response.message.transactions
              .map((pb) => TransactionModel.fromProto(pb))
              .toList();
        } catch (e) {
          
        }
      }

      // Fallback to JSON
      final response = await dio.get(
        url,
        queryParameters: {'user_id': userId},
      );

      if (response.statusCode == 200) {
        final List<dynamic> transactionsList = response.data['transactions'];
        return transactionsList
            .map((json) => TransactionModel.fromJson(json))
            .toList();
      } else {
        throw ServerException(message: 'Failed to fetch transactions for user');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to fetch transactions for user');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}