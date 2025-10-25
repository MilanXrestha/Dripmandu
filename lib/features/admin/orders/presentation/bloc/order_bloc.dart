import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';
import '../../../notifications/domain/usecases/notification_usecases.dart';

// ==================== EVENTS ====================
abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrdersEvent extends OrderEvent {
  final String? status;

  const LoadOrdersEvent({this.status});

  @override
  List<Object?> get props => [status];
}

class RefreshOrdersEvent extends OrderEvent {
  final String? status;

  const RefreshOrdersEvent({this.status});

  @override
  List<Object?> get props => [status];
}

class GetOrderEvent extends OrderEvent {
  final String id;

  const GetOrderEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class UpdateOrderStatusEvent extends OrderEvent {
  final String id;
  final String status;

  const UpdateOrderStatusEvent({required this.id, required this.status});

  @override
  List<Object?> get props => [id, status];
}

class LoadOrderStatisticsEvent extends OrderEvent {
  const LoadOrderStatisticsEvent();
}

class SetOrdersEvent extends OrderEvent {
  final List<OrderEntity> orders;
  final String? filter;

  const SetOrdersEvent(this.orders, {this.filter});

  @override
  List<Object?> get props => [orders, filter];
}

class SetOrderEvent extends OrderEvent {
  final OrderEntity order;

  const SetOrderEvent(this.order);

  @override
  List<Object?> get props => [order];
}

class SetOrderStatisticsEvent extends OrderEvent {
  final OrderStatisticsEntity statistics;

  const SetOrderStatisticsEvent(this.statistics);

  @override
  List<Object?> get props => [statistics];
}

// ==================== OPERATION TYPES ====================
enum OrderOperation { update, none }

// ==================== STATES ====================
abstract class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrdersLoaded extends OrderState {
  final List<OrderEntity> orders;
  final String? currentFilter;

  const OrdersLoaded({required this.orders, this.currentFilter});

  @override
  List<Object?> get props => [orders, currentFilter];
}

class OrderLoaded extends OrderState {
  final OrderEntity order;

  const OrderLoaded({required this.order});

  @override
  List<Object?> get props => [order];
}

class OrderStatisticsLoaded extends OrderState {
  final OrderStatisticsEntity statistics;

  const OrderStatisticsLoaded({required this.statistics});

  @override
  List<Object?> get props => [statistics];
}

// NEW: Updating Status State (shows immediately)
class OrderUpdatingStatus extends OrderState {
  final String orderId;
  final String newStatus;
  final List<OrderEntity> currentOrders;
  final String? currentFilter;

  const OrderUpdatingStatus({
    required this.orderId,
    required this.newStatus,
    required this.currentOrders,
    this.currentFilter,
  });

  @override
  List<Object?> get props => [orderId, newStatus, currentOrders, currentFilter];
}

// NEW: Sending Notification State
class OrderSendingNotification extends OrderState {
  final OrderEntity order;
  final List<OrderEntity> currentOrders;
  final String? currentFilter;

  const OrderSendingNotification({
    required this.order,
    required this.currentOrders,
    this.currentFilter,
  });

  @override
  List<Object?> get props => [order, currentOrders, currentFilter];
}

class OrderOperationSuccess extends OrderState {
  final String message;
  final OrderOperation operation;
  final List<OrderEntity> currentOrders;
  final String? currentFilter;

  const OrderOperationSuccess({
    required this.message,
    this.operation = OrderOperation.none,
    required this.currentOrders,
    this.currentFilter,
  });

  @override
  List<Object?> get props => [message, operation, currentOrders, currentFilter];
}

class OrderError extends OrderState {
  final String message;

  const OrderError({required this.message});

  @override
  List<Object?> get props => [message];
}

// ==================== BLOC ====================
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderUseCases orderUseCases;
  final NotificationUseCases notificationUseCases;

  List<OrderEntity>? _allOrders;
  String? _currentFilter;
  OrderStatisticsEntity? _cachedStatistics;

  OrderBloc({
    required this.orderUseCases,
    required this.notificationUseCases,
  }) : super(OrderInitial()) {
    on<LoadOrdersEvent>(_onLoadOrders);
    on<RefreshOrdersEvent>(_onRefreshOrders);
    on<GetOrderEvent>(_onGetOrder);
    on<UpdateOrderStatusEvent>(_onUpdateOrderStatus);
    on<LoadOrderStatisticsEvent>(_onLoadOrderStatistics);
    on<SetOrdersEvent>(_onSetOrders);
    on<SetOrderEvent>(_onSetOrder);
    on<SetOrderStatisticsEvent>(_onSetOrderStatistics);
  }

  // ==================== EVENT HANDLERS ====================

  Future<void> _onLoadOrders(
      LoadOrdersEvent event,
      Emitter<OrderState> emit,
      ) async {
    

    if (_allOrders != null && _allOrders!.isNotEmpty) {
      final filteredOrders = _filterOrders(_allOrders!, event.status);
      _currentFilter = event.status;
      
      emit(OrdersLoaded(orders: filteredOrders, currentFilter: event.status));
      return;
    }

    emit(OrderLoading());
    try {
      
      final orders = await orderUseCases.getOrders();
      _allOrders = orders;

      final filteredOrders = _filterOrders(orders, event.status);
      _currentFilter = event.status;

      
      emit(OrdersLoaded(orders: filteredOrders, currentFilter: event.status));
    } catch (e) {
      
      emit(OrderError(message: e.toString()));
    }
  }

  Future<void> _onRefreshOrders(
      RefreshOrdersEvent event,
      Emitter<OrderState> emit,
      ) async {
    emit(OrderLoading());
    try {
      
      final orders = await orderUseCases.getOrders();
      _allOrders = orders;

      final filteredOrders = _filterOrders(orders, event.status);
      _currentFilter = event.status;

      
      emit(OrdersLoaded(orders: filteredOrders, currentFilter: event.status));
    } catch (e) {
      
      if (_allOrders != null) {
        final filteredOrders = _filterOrders(_allOrders!, event.status);
        emit(OrdersLoaded(orders: filteredOrders, currentFilter: event.status));
      } else {
        emit(OrderError(message: e.toString()));
      }
    }
  }

  Future<void> _onGetOrder(
      GetOrderEvent event,
      Emitter<OrderState> emit,
      ) async {
    emit(OrderLoading());
    try {
      if (_allOrders != null) {
        final cachedOrder = _allOrders!.firstWhere(
              (order) => order.id == event.id,
          orElse: () => OrderEntity.empty(),
        );

        if (cachedOrder.id.isNotEmpty) {
          
          emit(OrderLoaded(order: cachedOrder));
          return;
        }
      }

      
      final order = await orderUseCases.getOrderById(event.id);
      emit(OrderLoaded(order: order));
    } catch (e) {
      
      emit(OrderError(message: e.toString()));
    }
  }

  // FIXED: Update Order Status with Immediate Snackbar
  Future<void> _onUpdateOrderStatus(
      UpdateOrderStatusEvent event,
      Emitter<OrderState> emit,
      ) async {
    final currentState = state;
    List<OrderEntity> currentOrders = [];

    // Get current orders to maintain UI
    if (currentState is OrdersLoaded) {
      currentOrders = currentState.orders;
    } else if (_allOrders != null) {
      currentOrders = _filterOrders(_allOrders!, _currentFilter);
    }

    try {
      

      // Step 1: Show "Updating..." immediately (keeps orders visible)
      emit(OrderUpdatingStatus(
        orderId: event.id,
        newStatus: event.status,
        currentOrders: currentOrders,
        currentFilter: _currentFilter,
      ));

      // Small delay to ensure snackbar shows
      await Future.delayed(const Duration(milliseconds: 50));

      // Step 2: Update order status on server
      final order = await orderUseCases.updateOrderStatus(event.id, event.status);

      // Step 3: Update in cache immediately
      if (_allOrders != null) {
        final index = _allOrders!.indexWhere((o) => o.id == order.id);
        if (index != -1) {
          _allOrders![index] = order;
          
        } else {
          _allOrders!.add(order);
          
        }
        currentOrders = _filterOrders(_allOrders!, _currentFilter);
      }

      // Step 4: Show "Sending notification..." (keeps orders visible)
      emit(OrderSendingNotification(
        order: order,
        currentOrders: currentOrders,
        currentFilter: _currentFilter,
      ));

      // Step 5: Send notification
      try {
        await _sendOrderStatusNotification(order, event.status);
        
      } catch (notifError) {
        
      }

      // Step 6: Show success message (keeps orders visible)
      emit(OrderOperationSuccess(
        message: 'Order status updated to ${event.status}',
        operation: OrderOperation.update,
        currentOrders: currentOrders,
        currentFilter: _currentFilter,
      ));

      // Step 7: After short delay, show updated list
      await Future.delayed(const Duration(milliseconds: 100));

      if (currentState is OrderLoaded) {
        emit(OrderLoaded(order: order));
      } else {
        emit(OrdersLoaded(orders: currentOrders, currentFilter: _currentFilter));
      }

      
    } catch (e) {
      
      emit(OrderError(message: e.toString()));

      await Future.delayed(const Duration(milliseconds: 1500));
      if (currentState is OrderLoaded) {
        emit(currentState);
      } else if (currentState is OrdersLoaded) {
        emit(currentState);
      } else if (currentOrders.isNotEmpty) {
        emit(OrdersLoaded(orders: currentOrders, currentFilter: _currentFilter));
      }
    }
  }

  Future<void> _onLoadOrderStatistics(
      LoadOrderStatisticsEvent event,
      Emitter<OrderState> emit,
      ) async {
    if (_cachedStatistics != null) {
      emit(OrderStatisticsLoaded(statistics: _cachedStatistics!));
      return;
    }

    emit(OrderLoading());
    try {
      final statistics = await orderUseCases.getOrderStatistics();
      _cachedStatistics = statistics;
      emit(OrderStatisticsLoaded(statistics: statistics));
    } catch (e) {
      emit(OrderError(message: e.toString()));
    }
  }

  void _onSetOrders(
      SetOrdersEvent event,
      Emitter<OrderState> emit,
      ) {
    
    _allOrders = event.orders;

    final filteredOrders = _filterOrders(event.orders, event.filter);
    _currentFilter = event.filter;

    
    emit(OrdersLoaded(orders: filteredOrders, currentFilter: event.filter));
  }

  void _onSetOrder(
      SetOrderEvent event,
      Emitter<OrderState> emit,
      ) {
    emit(OrderLoaded(order: event.order));
  }

  void _onSetOrderStatistics(
      SetOrderStatisticsEvent event,
      Emitter<OrderState> emit,
      ) {
    _cachedStatistics = event.statistics;
    emit(OrderStatisticsLoaded(statistics: event.statistics));
  }

  // ==================== HELPER METHODS ====================

  List<OrderEntity> _filterOrders(List<OrderEntity> orders, String? status) {
    if (status == null || status.isEmpty || status == 'all') {
      return orders;
    }

    final filtered = orders.where((order) {
      final orderStatus = order.orderStatus.trim().toLowerCase();
      final filterStatus = status.trim().toLowerCase();
      return orderStatus == filterStatus;
    }).toList();

    return filtered;
  }

  Future<void> _sendOrderStatusNotification(OrderEntity order, String newStatus) async {
    try {
      

      String productInfo = '';
      if (order.items.isNotEmpty) {
        if (order.items.length == 1) {
          productInfo = order.items.first.productName;
        } else if (order.items.length == 2) {
          productInfo = '${order.items[0].productName} and ${order.items[1].productName}';
        } else {
          productInfo = '${order.items[0].productName} and ${order.items.length - 1} other item${order.items.length - 1 > 1 ? 's' : ''}';
        }
      } else {
        productInfo = order.formattedOrderNumber;
      }

      String title;
      String body;
      String notificationType = 'order';

      switch (newStatus.toLowerCase()) {
        case 'processing':
          title = 'Order Confirmed! ✅';
          if (order.items.isNotEmpty) {
            body = 'Your order of $productInfo is being processed. We\'ll notify you once it\'s shipped.';
          } else {
            body = 'Your order $productInfo is being processed. We\'ll notify you once it\'s shipped.';
          }
          break;
        case 'shipped':
          title = 'Order Shipped! 📦';
          if (order.items.isNotEmpty) {
            body = 'Your order of $productInfo has been shipped and is on its way to you!';
          } else {
            body = 'Your order $productInfo has been shipped and is on its way to you!';
          }
          break;
        case 'delivered':
          title = 'Order Delivered! 🎉';
          if (order.items.isNotEmpty) {
            body = 'Your order of $productInfo has been delivered. Enjoy your purchase!';
          } else {
            body = 'Your order $productInfo has been delivered. Enjoy your purchase!';
          }
          break;
        case 'cancelled':
          title = 'Order Cancelled ❌';
          if (order.items.isNotEmpty) {
            body = 'Your order of $productInfo has been cancelled. If you have any questions, please contact support.';
          } else {
            body = 'Your order $productInfo has been cancelled. If you have any questions, please contact support.';
          }
          break;
        case 'returned':
          title = 'Order Return Initiated 🔄';
          if (order.items.isNotEmpty) {
            body = 'Return request for your order of $productInfo has been initiated.';
          } else {
            body = 'Return request for your order $productInfo has been initiated.';
          }
          break;
        case 'refunded':
          title = 'Order Refunded 💰';
          if (order.items.isNotEmpty) {
            body = 'Refund for your order of $productInfo has been processed. Amount will be credited within 5-7 business days.';
          } else {
            body = 'Refund for your order $productInfo has been processed. Amount will be credited within 5-7 business days.';
          }
          break;
        default:
          title = 'Order Status Updated 📋';
          if (order.items.isNotEmpty) {
            body = 'Your order of $productInfo has been updated to ${_capitalizeFirstLetter(newStatus)}.';
          } else {
            body = 'Your order $productInfo has been updated to ${_capitalizeFirstLetter(newStatus)}.';
          }
      }

      final customData = {
        'order_id': order.id,
        'order_number': order.formattedOrderNumber,
        'order_status': newStatus,
        'total_amount': order.totalAmount.toString(),
        'item_count': order.items.length.toString(),
      };

      if (order.items.isNotEmpty) {
        customData['first_product_name'] = order.items.first.productName;
        customData['first_product_image'] = order.items.first.imageUrl;
      }

      await notificationUseCases.sendNotification(
        title: title,
        body: body,
        type: notificationType,
        referenceId: order.id,
        userIds: [order.userId],
        sendToAll: false,
        customData: customData,
      );

      
      
      
    } catch (e) {
      
      rethrow;
    }
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}