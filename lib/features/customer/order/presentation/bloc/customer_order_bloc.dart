import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../admin/orders/domain/entities/order_entity.dart';
import '../../data/repositories/customer_order_repository.dart';
import 'customer_order_event.dart';
import 'customer_order_state.dart';


// Bloc
class CustomerOrderBloc extends Bloc<CustomerOrderEvent, CustomerOrderState> {
  final CustomerOrderRepository repository;

  CustomerOrderBloc({required this.repository}) : super(CustomerOrderInitial()) {
    on<LoadUserOrdersEvent>(_onLoadUserOrders);
    on<LoadOrderDetailEvent>(_onLoadOrderDetail);
    on<RefreshOrdersEvent>(_onRefreshOrders);
  }

  Future<void> _onLoadUserOrders(
      LoadUserOrdersEvent event,
      Emitter<CustomerOrderState> emit,
      ) async {
    emit(CustomerOrderLoading());
    try {
      final orders = await repository.getUserOrders();
      // Sort by created date, newest first
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      emit(CustomerOrdersLoaded(orders));
    } catch (e) {
      emit(CustomerOrderError(e.toString()));
    }
  }

  Future<void> _onLoadOrderDetail(
      LoadOrderDetailEvent event,
      Emitter<CustomerOrderState> emit,
      ) async {
    emit(CustomerOrderLoading());
    try {
      final order = await repository.getOrderById(event.orderId);
      emit(CustomerOrderDetailLoaded(order));
    } catch (e) {
      emit(CustomerOrderError(e.toString()));
    }
  }

  Future<void> _onRefreshOrders(
      RefreshOrdersEvent event,
      Emitter<CustomerOrderState> emit,
      ) async {
    try {
      final orders = await repository.getUserOrders();
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      emit(CustomerOrdersLoaded(orders));
    } catch (e) {
      emit(CustomerOrderError(e.toString()));
    }
  }
}