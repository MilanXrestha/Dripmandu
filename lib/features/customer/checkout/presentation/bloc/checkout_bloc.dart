import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:esewa_flutter_sdk/esewa_payment_success_result.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../../../core/services/esewa_payment_service.dart';
import '../../../../admin/cart/domain/usecases/cart_usecases.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_event.dart';
import '../../domain/usecases/checkout_usecases.dart';
import 'checkout_event.dart';
import 'checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  final CheckoutUseCases checkoutUseCases;
  final CartUseCases cartUseCases;
  final EsewaPaymentService esewaPaymentService;

  CheckoutBloc({
    required this.checkoutUseCases,
    required this.cartUseCases,
    required this.esewaPaymentService,
  }) : super(const CheckoutState()) {
    on<CheckoutLoadEvent>(_onLoad);
    on<CheckoutLoadAddressesEvent>(_onLoadAddresses);
    on<CheckoutSelectAddressEvent>(_onSelectAddress);
    on<CheckoutSelectPaymentMethodEvent>(_onSelectPaymentMethod);
    on<CheckoutAddAddressEvent>(_onAddAddress);
    on<CheckoutPlaceOrderEvent>(_onPlaceOrder);
    on<CheckoutProcessEsewaPaymentEvent>(_onProcessEsewaPayment);
    on<CheckoutConfirmOrderEvent>(_onConfirmOrder);
    on<CheckoutDeleteAddressEvent>(_onDeleteAddress);
    on<CheckoutSetDefaultAddressEvent>(_onSetDefaultAddress);
    on<CheckoutUpdateAddressEvent>(_onUpdateAddress);
  }

  Future<void> _onDeleteAddress(
    CheckoutDeleteAddressEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      

      final updatedAddresses = state.addresses
          .where((addr) => addr.id != event.addressId)
          .toList();

      final newSelectedAddress = state.selectedAddress?.id == event.addressId
          ? (updatedAddresses.isNotEmpty ? updatedAddresses.first : null)
          : state.selectedAddress;

      emit(
        state.copyWith(
          addresses: updatedAddresses,
          selectedAddress: newSelectedAddress,
          status: CheckoutStatus.addressesLoaded,
        ),
      );

      await checkoutUseCases.deleteAddress(event.addressId);
      
    } catch (e) {
      
      add(const CheckoutLoadAddressesEvent());
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: 'Failed to delete address: $e',
        ),
      );
    }
  }

  Future<void> _onSetDefaultAddress(
    CheckoutSetDefaultAddressEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      

      final updatedAddresses = state.addresses.map((addr) {
        return addr.copyWith(isDefault: addr.id == event.addressId);
      }).toList();

      updatedAddresses.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return 0;
      });

      emit(
        state.copyWith(
          addresses: updatedAddresses,
          status: CheckoutStatus.addressesLoaded,
        ),
      );

      await checkoutUseCases.setDefaultAddress(event.addressId);
      
    } catch (e) {
      
      add(const CheckoutLoadAddressesEvent());
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: 'Failed to set default address: $e',
        ),
      );
    }
  }

  Future<void> _onUpdateAddress(
    CheckoutUpdateAddressEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      emit(state.copyWith(status: CheckoutStatus.loading));

      

      await checkoutUseCases.updateAddress(
        addressId: event.addressId,
        fullName: event.fullName,
        phoneNumber: event.phoneNumber,
        addressLine1: event.addressLine1,
        addressLine2: event.addressLine2,
        city: event.city,
        state: event.state,
        postalCode: event.postalCode,
        country: event.country,
        isDefault: event.isDefault,
      );

      

      emit(state.copyWith(status: CheckoutStatus.addressesLoaded));
      add(const CheckoutLoadAddressesEvent());
    } catch (e) {
      
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: 'Failed to update address: $e',
        ),
      );
    }
  }

  Future<void> _onLoad(
    CheckoutLoadEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(state.copyWith(status: CheckoutStatus.loading));

    final subtotal = event.cart.total;
    final vat = subtotal * 0.13;
    final total = subtotal + vat;

    emit(
      state.copyWith(
        cart: event.cart,
        subtotal: subtotal,
        vat: vat,
        total: total,
      ),
    );

    add(const CheckoutLoadAddressesEvent());
  }

  Future<void> _onLoadAddresses(
    CheckoutLoadAddressesEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      emit(state.copyWith(status: CheckoutStatus.loading));

      final addresses = await checkoutUseCases.getUserAddresses();

      final defaultAddress = addresses.where((a) => a.isDefault).firstOrNull;
      final selectedAddress =
          defaultAddress ?? (addresses.isNotEmpty ? addresses.first : null);

      emit(
        state.copyWith(
          status: CheckoutStatus.addressesLoaded,
          addresses: addresses,
          selectedAddress: selectedAddress,
          errorMessage: '',
        ),
      );
    } catch (e) {
      
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: 'Failed to load addresses: $e',
        ),
      );
    }
  }

  void _onSelectAddress(
    CheckoutSelectAddressEvent event,
    Emitter<CheckoutState> emit,
  ) {
    emit(
      state.copyWith(
        selectedAddress: event.address,
        status: CheckoutStatus.addressesLoaded,
      ),
    );
  }

  void _onSelectPaymentMethod(
    CheckoutSelectPaymentMethodEvent event,
    Emitter<CheckoutState> emit,
  ) {
    emit(state.copyWith(selectedPaymentMethod: event.paymentMethod));
  }

  Future<void> _onAddAddress(
    CheckoutAddAddressEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      emit(state.copyWith(status: CheckoutStatus.loading));

      final newAddress = await checkoutUseCases.addAddress(
        fullName: event.fullName,
        phoneNumber: event.phoneNumber,
        addressLine1: event.addressLine1,
        addressLine2: event.addressLine2,
        city: event.city,
        state: event.state,
        postalCode: event.postalCode,
        country: event.country,
        isDefault: event.isDefault,
      );

      

      // Sync with CustomerDataBloc
      di.sl<CustomerDataBloc>().add(const RefreshAddressesEvent());

      emit(state.copyWith(status: CheckoutStatus.addressesLoaded));
      add(const CheckoutLoadAddressesEvent());
    } catch (e) {
      
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: 'Failed to add address: $e',
        ),
      );
    }
  }

  Future<void> _onPlaceOrder(
    CheckoutPlaceOrderEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    if (!state.canPlaceOrder) {
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: 'Please select a delivery address',
        ),
      );
      return;
    }

    try {
      emit(state.copyWith(status: CheckoutStatus.loading));

      
      
      

      final order = await checkoutUseCases.createOrder(
        shippingAddressId: state.selectedAddress!.id,
        paymentMethod: state.selectedPaymentMethod,
      );

      
      
      

      emit(
        state.copyWith(
          status: CheckoutStatus.orderCreated,
          order: order,
          errorMessage: '',
        ),
      );

      if (state.selectedPaymentMethod == 'esewa') {
        await _initiateEsewaPayment(order, emit);
      } else {
        add(const CheckoutConfirmOrderEvent());
      }
    } catch (e) {
      

      String errorMessage = 'Failed to place order: $e';

      if (e.toString().contains('Stock validation failed') ||
          e.toString().contains('Insufficient stock')) {
        errorMessage =
            '⚠️ Some items in your cart are out of stock or have insufficient quantity. Please update your cart and try again.';

        emit(
          state.copyWith(
            status: CheckoutStatus.stockError,
            errorMessage: errorMessage,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: errorMessage,
        ),
      );
    }
  }

  Future<void> _initiateEsewaPayment(
    dynamic order,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      emit(state.copyWith(status: CheckoutStatus.paymentPending));

      
      
      

      final result = await esewaPaymentService.initiatePayment(
        orderId: order.id,
        productName: 'Order #${order.id}',
        amount: state.total,
        callbackUrl: '',
      );

      
      
      
      

      if (result.success && result.data != null) {
        
        add(CheckoutProcessEsewaPaymentEvent(result.data));
      } else if (result.cancelled) {
        
        emit(
          state.copyWith(
            status: CheckoutStatus.orderCreated,
            errorMessage:
                'Payment cancelled. Your order has been created but not paid.',
          ),
        );
      } else {
        
        emit(
          state.copyWith(
            status: CheckoutStatus.error,
            errorMessage:
                'Payment failed: ${result.error ?? "Unknown error"}. Please try again or use Cash on Delivery.',
          ),
        );
      }
    } catch (e) {
      
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: 'Payment failed: $e',
        ),
      );
    }
  }

  Future<void> _onProcessEsewaPayment(
    CheckoutProcessEsewaPaymentEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      emit(state.copyWith(status: CheckoutStatus.paymentProcessing));

      
      
      
      

      final verification = await esewaPaymentService.verifyTransaction(
        event.esewaResult,
      );

      

      if (verification.success) {
        

        try {
          

          final updatedOrder = await checkoutUseCases.updateOrderPayment(
            orderId: state.order!.id,
            transactionId: event.esewaResult.refId ?? '',
            providerResponse: verification.transactionData.toString(),
          );

          
          
          

          emit(
            state.copyWith(
              status: CheckoutStatus.orderConfirmed,
              order: updatedOrder,
              errorMessage: '',
            ),
          );

          // Clear cart after successful payment
          await _clearCart();
        } catch (e) {
          
          emit(
            state.copyWith(
              status: CheckoutStatus.error,
              errorMessage: 'Payment successful but failed to update order: $e',
            ),
          );
        }
      } else {
        
        emit(
          state.copyWith(
            status: CheckoutStatus.error,
            errorMessage:
                'Payment verification failed: ${verification.message}',
          ),
        );
      }
    } catch (e) {
      
      emit(
        state.copyWith(
          status: CheckoutStatus.error,
          errorMessage: 'Payment processing failed: $e',
        ),
      );
    }
  }

  Future<void> _onConfirmOrder(
    CheckoutConfirmOrderEvent event,
    Emitter<CheckoutState> emit,
  ) async {
    

    emit(
      state.copyWith(status: CheckoutStatus.orderConfirmed, errorMessage: ''),
    );

    // Clear cart after order confirmation
    await _clearCart();
  }

  // Clear cart on backend
  Future<void> _clearCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        

        // Clear backend cart
        await cartUseCases.clearCart(user.uid);

        
      } catch (e) {
        
      }
    }
  }
}
