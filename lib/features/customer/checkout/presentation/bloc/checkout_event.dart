import 'package:equatable/equatable.dart';
import 'package:esewa_flutter_sdk/esewa_payment_success_result.dart';
import '../../../../admin/cart/domain/entities/cart_entity.dart';
import '../../../authentication/data/models/user_model.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

class CheckoutLoadEvent extends CheckoutEvent {
  final CartEntity cart;

  const CheckoutLoadEvent(this.cart);

  @override
  List<Object?> get props => [cart];
}

class CheckoutLoadAddressesEvent extends CheckoutEvent {
  const CheckoutLoadAddressesEvent();
}

class CheckoutSelectAddressEvent extends CheckoutEvent {
  final AddressModel address;

  const CheckoutSelectAddressEvent(this.address);

  @override
  List<Object?> get props => [address];
}

class CheckoutSelectPaymentMethodEvent extends CheckoutEvent {
  final String paymentMethod; // 'esewa' or 'cash_on_delivery'

  const CheckoutSelectPaymentMethodEvent(this.paymentMethod);

  @override
  List<Object?> get props => [paymentMethod];
}

class CheckoutAddAddressEvent extends CheckoutEvent {
  final String fullName;
  final String phoneNumber;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  const CheckoutAddAddressEvent({
    required this.fullName,
    required this.phoneNumber,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.isDefault = false,
  });

  @override
  List<Object?> get props => [
    fullName,
    phoneNumber,
    addressLine1,
    addressLine2,
    city,
    state,
    postalCode,
    country,
    isDefault,
  ];
}

class CheckoutPlaceOrderEvent extends CheckoutEvent {
  const CheckoutPlaceOrderEvent();
}

class CheckoutProcessEsewaPaymentEvent extends CheckoutEvent {
  final EsewaPaymentSuccessResult esewaResult;

  const CheckoutProcessEsewaPaymentEvent(this.esewaResult);

  @override
  List<Object?> get props => [esewaResult];
}

class CheckoutConfirmOrderEvent extends CheckoutEvent {
  const CheckoutConfirmOrderEvent();
}


class CheckoutDeleteAddressEvent extends CheckoutEvent {
  final String addressId;

  const CheckoutDeleteAddressEvent(this.addressId);

  @override
  List<Object?> get props => [addressId];
}

class CheckoutSetDefaultAddressEvent extends CheckoutEvent {
  final String addressId;

  const CheckoutSetDefaultAddressEvent(this.addressId);

  @override
  List<Object?> get props => [addressId];
}

class CheckoutUpdateAddressEvent extends CheckoutEvent {
  final String addressId;
  final String fullName;
  final String phoneNumber;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;

  const CheckoutUpdateAddressEvent({
    required this.addressId,
    required this.fullName,
    required this.phoneNumber,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.isDefault = false,
  });

  @override
  List<Object?> get props => [
    addressId,
    fullName,
    phoneNumber,
    addressLine1,
    addressLine2,
    city,
    state,
    postalCode,
    country,
    isDefault,
  ];
}