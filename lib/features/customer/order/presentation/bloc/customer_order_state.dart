// States
import 'package:equatable/equatable.dart';

import '../../../../admin/orders/domain/entities/order_entity.dart';

abstract class CustomerOrderState extends Equatable {
  const CustomerOrderState();

  @override
  List<Object?> get props => [];
}

class CustomerOrderInitial extends CustomerOrderState {}

class CustomerOrderLoading extends CustomerOrderState {}

class CustomerOrdersLoaded extends CustomerOrderState {
  final List<OrderEntity> orders;

  const CustomerOrdersLoaded(this.orders);

  @override
  List<Object?> get props => [orders];
}

class CustomerOrderDetailLoaded extends CustomerOrderState {
  final OrderEntity order;

  const CustomerOrderDetailLoaded(this.order);

  @override
  List<Object?> get props => [order];
}

class CustomerOrderError extends CustomerOrderState {
  final String message;

  const CustomerOrderError(this.message);

  @override
  List<Object?> get props => [message];
}
