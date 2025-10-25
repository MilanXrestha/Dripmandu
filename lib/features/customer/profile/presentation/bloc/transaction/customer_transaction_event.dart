import 'package:equatable/equatable.dart';

abstract class CustomerTransactionEvent extends Equatable {
  const CustomerTransactionEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserTransactionsEvent extends CustomerTransactionEvent {
  final bool forceRefresh;

  const LoadUserTransactionsEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

class RefreshUserTransactionsEvent extends CustomerTransactionEvent {
  const RefreshUserTransactionsEvent();
}

class FilterTransactionsByStatusEvent extends CustomerTransactionEvent {
  final String status;

  const FilterTransactionsByStatusEvent(this.status);

  @override
  List<Object?> get props => [status];
}