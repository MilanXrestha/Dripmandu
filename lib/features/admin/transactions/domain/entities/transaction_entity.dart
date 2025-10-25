import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final String id;
  final String userId;
  final String orderId;
  final double amount;
  final String paymentMethod;
  final String transactionId;
  final String status;
  final String providerResponse;
  final String createdAt;

  const TransactionEntity({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.amount,
    required this.paymentMethod,
    required this.transactionId,
    required this.status,
    this.providerResponse = '',
    required this.createdAt,
  });

  factory TransactionEntity.empty() => const TransactionEntity(
    id: '',
    userId: '',
    orderId: '',
    amount: 0.0,
    paymentMethod: '',
    transactionId: '',
    status: '',
    providerResponse: '',
    createdAt: '',
  );

  TransactionEntity copyWith({
    String? id,
    String? userId,
    String? orderId,
    double? amount,
    String? paymentMethod,
    String? transactionId,
    String? status,
    String? providerResponse,
    String? createdAt,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionId: transactionId ?? this.transactionId,
      status: status ?? this.status,
      providerResponse: providerResponse ?? this.providerResponse,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id, userId, orderId, amount, paymentMethod,
    transactionId, status, providerResponse, createdAt
  ];
}

class TransactionListResponse extends Equatable {
  final List<TransactionEntity> transactions;
  final int total;

  const TransactionListResponse({
    required this.transactions,
    required this.total,
  });

  @override
  List<Object?> get props => [transactions, total];
}