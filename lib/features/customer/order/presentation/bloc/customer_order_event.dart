// Events
import 'package:equatable/equatable.dart';

abstract class CustomerOrderEvent extends Equatable {
  const CustomerOrderEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserOrdersEvent extends CustomerOrderEvent {
  const LoadUserOrdersEvent();
}

class LoadOrderDetailEvent extends CustomerOrderEvent {
  final String orderId;

  const LoadOrderDetailEvent(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class RefreshOrdersEvent extends CustomerOrderEvent {
  const RefreshOrdersEvent();
}