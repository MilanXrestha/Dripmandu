import 'package:equatable/equatable.dart';
import '../../../../admin/cart/domain/entities/cart_entity.dart';
import '../../data/models/cart_display_item.dart';

enum CartStatus { initial, loading, loaded, error }

class CartState extends Equatable {
  final CartStatus status;
  final CartEntity cart;
  final List<CartDisplayItem> displayItems; // NEW
  final String errorMessage;
  final bool isRefreshing;

  const CartState({
    this.status = CartStatus.initial,
    this.cart = const CartEntity(
      id: '',
      userId: '',
      items: [],
      total: 0.0,
      itemCount: 0,
    ),
    this.displayItems = const [], // NEW
    this.errorMessage = '',
    this.isRefreshing = false,
  });

  CartState copyWith({
    CartStatus? status,
    CartEntity? cart,
    List<CartDisplayItem>? displayItems, // NEW
    String? errorMessage,
    bool? isRefreshing,
  }) {
    return CartState(
      status: status ?? this.status,
      cart: cart ?? this.cart,
      displayItems: displayItems ?? this.displayItems, // NEW
      errorMessage: errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [
    status,
    cart,
    displayItems, // NEW
    errorMessage,
    isRefreshing,
  ];
}