import '../entities/transaction_entity.dart';

abstract class TransactionRepository {
  Future<TransactionListResponse> getTransactions({int page, int limit});
  Future<TransactionEntity> getTransactionById(String id);
  Future<List<TransactionEntity>> getTransactionsByOrderId(String orderId);
  Future<List<TransactionEntity>> getTransactionsByUserId(String userId);
}