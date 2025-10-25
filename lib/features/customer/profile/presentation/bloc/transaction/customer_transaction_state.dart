import 'package:equatable/equatable.dart';
import '../../../../../admin/transactions/domain/entities/transaction_entity.dart';

enum CustomerTransactionStatus {
  initial,
  loading,
  loaded,
  refreshing,
  error,
}

class CustomerTransactionState extends Equatable {
  final CustomerTransactionStatus status;
  final List<TransactionEntity> transactions;
  final List<TransactionEntity> filteredTransactions;
  final String selectedFilter;
  final String errorMessage;
  final int totalCount;

  const CustomerTransactionState({
    this.status = CustomerTransactionStatus.initial,
    this.transactions = const [],
    this.filteredTransactions = const [],
    this.selectedFilter = 'all',
    this.errorMessage = '',
    this.totalCount = 0,
  });

  CustomerTransactionState copyWith({
    CustomerTransactionStatus? status,
    List<TransactionEntity>? transactions,
    List<TransactionEntity>? filteredTransactions,
    String? selectedFilter,
    String? errorMessage,
    int? totalCount,
  }) {
    return CustomerTransactionState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      filteredTransactions: filteredTransactions ?? this.filteredTransactions,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      errorMessage: errorMessage ?? this.errorMessage,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  List<TransactionEntity> get displayTransactions => filteredTransactions;

  @override
  List<Object?> get props => [
    status,
    transactions,
    filteredTransactions,
    selectedFilter,
    errorMessage,
    totalCount,
  ];

  @override
  bool get stringify => true;
}