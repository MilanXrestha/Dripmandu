import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local/transaction_local_datasource.dart';
import '../datasources/remote/transaction_remote_datasource.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionRemoteDataSource remoteDataSource;
  final TransactionLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  TransactionRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<TransactionListResponse> getTransactions({int page = 1, int limit = 20}) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getTransactions(page: page, limit: limit);

        // Cache the data for offline access (only cache first page)
        if (page == 1) {
          await localDataSource.cacheTransactions(
              result.transactions,
              result.total
          );
        }

        // Convert from model to entity
        return TransactionListResponse(
          transactions: result.transactions,
          total: result.total,
        );
      } on ServerException catch (e) {
        // If server error, try to get cached data
        if (page == 1) {
          final cachedResponse = await localDataSource.getCachedTransactionListResponse();
          if (cachedResponse.transactions.isNotEmpty) {
            
            return TransactionListResponse(
              transactions: cachedResponse.transactions,
              total: cachedResponse.total,
            );
          }
        }
        throw Exception(e.message);
      }
    } else {
      // No internet, get cached data
      if (page == 1) {
        final cachedResponse = await localDataSource.getCachedTransactionListResponse();
        if (cachedResponse.transactions.isNotEmpty) {
          
          return TransactionListResponse(
            transactions: cachedResponse.transactions,
            total: cachedResponse.total,
          );
        }
      }
      throw Exception('No internet connection');
    }
  }

  @override
  Future<TransactionEntity> getTransactionById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getTransactionById(id);
        return result;
      } on ServerException catch (e) {
        // Try to find in cached data
        final cachedTransactions = await localDataSource.getCachedTransactions();
        try {
          final transaction = cachedTransactions.firstWhere((t) => t.id == id);
          return transaction;
        } catch (_) {
          throw Exception(e.message);
        }
      }
    } else {
      // Try to find in cached data
      final cachedTransactions = await localDataSource.getCachedTransactions();
      try {
        final transaction = cachedTransactions.firstWhere((t) => t.id == id);
        return transaction;
      } catch (_) {
        throw Exception('No internet connection and transaction not found in cache');
      }
    }
  }

  @override
  Future<List<TransactionEntity>> getTransactionsByOrderId(String orderId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getTransactionsByOrderId(orderId);
        return result;
      } on ServerException catch (e) {
        // Try to find in cached data
        final cachedTransactions = await localDataSource.getCachedTransactions();
        final filteredTransactions = cachedTransactions.where((t) => t.orderId == orderId).toList();
        if (filteredTransactions.isNotEmpty) {
          return filteredTransactions;
        }
        throw Exception(e.message);
      }
    } else {
      // Try to find in cached data
      final cachedTransactions = await localDataSource.getCachedTransactions();
      final filteredTransactions = cachedTransactions.where((t) => t.orderId == orderId).toList();
      if (filteredTransactions.isNotEmpty) {
        return filteredTransactions;
      }
      throw Exception('No internet connection');
    }
  }

  @override
  Future<List<TransactionEntity>> getTransactionsByUserId(String userId) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getTransactionsByUserId(userId);
        return result;
      } on ServerException catch (e) {
        // Try to find in cached data
        final cachedTransactions = await localDataSource.getCachedTransactions();
        final filteredTransactions = cachedTransactions.where((t) => t.userId == userId).toList();
        if (filteredTransactions.isNotEmpty) {
          return filteredTransactions;
        }
        throw Exception(e.message);
      }
    } else {
      // Try to find in cached data
      final cachedTransactions = await localDataSource.getCachedTransactions();
      final filteredTransactions = cachedTransactions.where((t) => t.userId == userId).toList();
      if (filteredTransactions.isNotEmpty) {
        return filteredTransactions;
      }
      throw Exception('No internet connection');
    }
  }
}