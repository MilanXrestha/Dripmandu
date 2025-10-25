import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

class TransactionUseCases {
  final TransactionRepository repository;

  TransactionUseCases(this.repository);

  Future<TransactionListResponse> getTransactions({int page = 1, int limit = 20}) async {
    return await repository.getTransactions(page: page, limit: limit);
  }

  Future<TransactionEntity> getTransactionById(String id) async {
    return await repository.getTransactionById(id);
  }

  Future<List<TransactionEntity>> getTransactionsByOrderId(String orderId) async {
    return await repository.getTransactionsByOrderId(orderId);
  }

  Future<List<TransactionEntity>> getTransactionsByUserId(String userId) async {
    return await repository.getTransactionsByUserId(userId);
  }
}