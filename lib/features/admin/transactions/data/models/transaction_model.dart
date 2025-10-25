import '../../../../../../../generated/protos/transaction.pb.dart' as proto;
import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  final proto.Transaction? protoTransaction;

  const TransactionModel({
    required super.id,
    required super.userId,
    required super.orderId,
    required super.amount,
    required super.paymentMethod,
    required super.transactionId,
    required super.status,
    super.providerResponse,
    required super.createdAt,
    this.protoTransaction,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id']?.toString() ?? '', // Convert int to string
      userId: json['user_id']?.toString() ?? '', // Convert int to string
      orderId: json['order_id']?.toString() ?? '', // Convert int to string
      amount: (json['amount'] is int)
          ? (json['amount'] as int).toDouble()
          : json['amount']?.toDouble() ?? 0.0,
      paymentMethod: json['payment_method']?.toString() ?? '',
      transactionId: json['transaction_id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      providerResponse: json['provider_response']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  factory TransactionModel.fromProto(proto.Transaction pb) {
    return TransactionModel(
      id: pb.id,
      userId: pb.userId,
      orderId: pb.orderId,
      amount: pb.amount,
      paymentMethod: pb.paymentMethod,
      transactionId: pb.transactionId,
      status: pb.status,
      providerResponse: pb.providerResponse,
      createdAt: pb.createdAt,
      protoTransaction: pb,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'order_id': orderId,
      'amount': amount,
      'payment_method': paymentMethod,
      'transaction_id': transactionId,
      'status': status,
      'provider_response': providerResponse,
      'created_at': createdAt,
    };
  }

  proto.Transaction toProto() {
    if (protoTransaction != null) return protoTransaction!;

    final pb = proto.Transaction();
    pb.id = id;
    pb.userId = userId;
    pb.orderId = orderId;
    pb.amount = amount;
    pb.paymentMethod = paymentMethod;
    pb.transactionId = transactionId;
    pb.status = status;
    pb.providerResponse = providerResponse;
    pb.createdAt = createdAt;

    return pb;
  }

  factory TransactionModel.fromEntity(TransactionEntity entity) {
    final pb = proto.Transaction();
    pb.id = entity.id;
    pb.userId = entity.userId;
    pb.orderId = entity.orderId;
    pb.amount = entity.amount;
    pb.paymentMethod = entity.paymentMethod;
    pb.transactionId = entity.transactionId;
    pb.status = entity.status;
    pb.providerResponse = entity.providerResponse;
    pb.createdAt = entity.createdAt;

    return TransactionModel(
      id: entity.id,
      userId: entity.userId,
      orderId: entity.orderId,
      amount: entity.amount,
      paymentMethod: entity.paymentMethod,
      transactionId: entity.transactionId,
      status: entity.status,
      providerResponse: entity.providerResponse,
      createdAt: entity.createdAt,
      protoTransaction: pb,
    );
  }
}

class TransactionListResponseModel {
  final List<TransactionModel> transactions;
  final int total;

  const TransactionListResponseModel({
    required this.transactions,
    required this.total,
  });

  factory TransactionListResponseModel.fromJson(Map<String, dynamic> json) {
    final transactionsList = (json['transactions'] as List)
        .map((item) => TransactionModel.fromJson(item))
        .toList();

    return TransactionListResponseModel(
      transactions: transactionsList,
      total: json['total'] ?? 0,
    );
  }

  factory TransactionListResponseModel.fromProto(proto.TransactionListResponse response) {
    final transactions = response.transactions
        .map((item) => TransactionModel.fromProto(item))
        .toList();

    return TransactionListResponseModel(
      transactions: transactions,
      total: response.total,
    );
  }

  TransactionListResponse toEntity() {
    return TransactionListResponse(
      transactions: transactions,
      total: total,
    );
  }
}