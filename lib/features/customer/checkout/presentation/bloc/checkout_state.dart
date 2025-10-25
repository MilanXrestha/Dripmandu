import 'package:equatable/equatable.dart';
import '../../../../admin/cart/domain/entities/cart_entity.dart';
import '../../../../admin/orders/domain/entities/order_entity.dart';
import '../../../authentication/data/models/user_model.dart';

enum CheckoutStatus {
  initial,
  loading,
  addressesLoaded,
  orderCreated,
  paymentPending,
  paymentProcessing,
  orderConfirmed,
  stockError,  // NEW - For stock validation errors
  error,
}

class CheckoutState extends Equatable {
  final CheckoutStatus status;
  final CartEntity? cart;
  final List<AddressModel> addresses;
  final AddressModel? selectedAddress;
  final String selectedPaymentMethod;
  final OrderEntity? order;
  final String errorMessage;
  final double subtotal;
  final double vat;
  final double total;

  const CheckoutState({
    this.status = CheckoutStatus.initial,
    this.cart,
    this.addresses = const [],
    this.selectedAddress,
    this.selectedPaymentMethod = 'cash_on_delivery',
    this.order,
    this.errorMessage = '',
    this.subtotal = 0.0,
    this.vat = 0.0,
    this.total = 0.0,
  });

  CheckoutState copyWith({
    CheckoutStatus? status,
    CartEntity? cart,
    List<AddressModel>? addresses,
    AddressModel? selectedAddress,
    String? selectedPaymentMethod,
    OrderEntity? order,
    String? errorMessage,
    double? subtotal,
    double? vat,
    double? total,
  }) {
    return CheckoutState(
      status: status ?? this.status,
      cart: cart ?? this.cart,
      addresses: addresses ?? this.addresses,
      selectedAddress: selectedAddress ?? this.selectedAddress,
      selectedPaymentMethod: selectedPaymentMethod ?? this.selectedPaymentMethod,
      order: order ?? this.order,
      errorMessage: errorMessage ?? this.errorMessage,
      subtotal: subtotal ?? this.subtotal,
      vat: vat ?? this.vat,
      total: total ?? this.total,
    );
  }

  bool get canPlaceOrder =>
      selectedAddress != null && cart != null && cart!.items.isNotEmpty;

  @override
  List<Object?> get props => [
    status,
    cart,
    addresses,
    selectedAddress,
    selectedPaymentMethod,
    order,
    errorMessage,
    subtotal,
    vat,
    total,
  ];
}