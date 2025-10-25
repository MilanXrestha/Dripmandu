import 'package:equatable/equatable.dart';
import '../../../authentication/data/models/user_model.dart'; // ADD

abstract class CustomerDataEvent extends Equatable {
  const CustomerDataEvent();

  @override
  List<Object?> get props => [];
}

class InitializeCustomerDataEvent extends CustomerDataEvent {
  const InitializeCustomerDataEvent();
}

class LoadInitialDataEvent extends CustomerDataEvent {
  const LoadInitialDataEvent();
}

class RefreshAllDataEvent extends CustomerDataEvent {
  const RefreshAllDataEvent();
}

class RefreshBannersEvent extends CustomerDataEvent {
  const RefreshBannersEvent();
}

class RefreshCategoriesEvent extends CustomerDataEvent {
  const RefreshCategoriesEvent();
}

class RefreshProductsEvent extends CustomerDataEvent {
  const RefreshProductsEvent();
}

class RefreshFeaturedProductsEvent extends CustomerDataEvent {
  const RefreshFeaturedProductsEvent();
}

class RefreshNewArrivalsEvent extends CustomerDataEvent {
  const RefreshNewArrivalsEvent();
}

class RefreshTopRatedProductsEvent extends CustomerDataEvent {
  const RefreshTopRatedProductsEvent();
}

class RefreshBestDealsEvent extends CustomerDataEvent {
  const RefreshBestDealsEvent();
}

class RefreshNotificationsEvent extends CustomerDataEvent {
  const RefreshNotificationsEvent();
}

class UpdateNotificationCountEvent extends CustomerDataEvent {
  final int unreadCount;

  const UpdateNotificationCountEvent(this.unreadCount);

  @override
  List<Object?> get props => [unreadCount];
}

class RefreshWishlistEvent extends CustomerDataEvent {
  const RefreshWishlistEvent();
}

class RefreshCartEvent extends CustomerDataEvent {
  const RefreshCartEvent();
}

class RefreshReviewStatisticsEvent extends CustomerDataEvent {
  const RefreshReviewStatisticsEvent();
}

class RefreshProductReviewsEvent extends CustomerDataEvent {
  final String productId;

  const RefreshProductReviewsEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class CacheProductReviewsEvent extends CustomerDataEvent {
  final String productId;

  const CacheProductReviewsEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class CheckCanReviewProductEvent extends CustomerDataEvent {
  final String productId;

  const CheckCanReviewProductEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class UpdateCanReviewProductEvent extends CustomerDataEvent {
  final String productId;
  final bool canReview;

  const UpdateCanReviewProductEvent(this.productId, this.canReview);

  @override
  List<Object?> get props => [productId, canReview];
}

// ADD ADDRESS EVENTS
class RefreshAddressesEvent extends CustomerDataEvent {
  const RefreshAddressesEvent();
}

class AddAddressEvent extends CustomerDataEvent {
  final AddressModel address;

  const AddAddressEvent(this.address);

  @override
  List<Object?> get props => [address];
}

class UpdateAddressEvent extends CustomerDataEvent {
  final AddressModel address;

  const UpdateAddressEvent(this.address);

  @override
  List<Object?> get props => [address];
}

class DeleteAddressEvent extends CustomerDataEvent {
  final String addressId;

  const DeleteAddressEvent(this.addressId);

  @override
  List<Object?> get props => [addressId];
}

class SetDefaultAddressEvent extends CustomerDataEvent {
  final String addressId;

  const SetDefaultAddressEvent(this.addressId);

  @override
  List<Object?> get props => [addressId];
}