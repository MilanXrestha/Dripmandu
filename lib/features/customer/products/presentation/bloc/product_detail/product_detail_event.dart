import 'package:equatable/equatable.dart';

abstract class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

class ProductDetailLoadEvent extends ProductDetailEvent {
  final String productId;

  const ProductDetailLoadEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ProductDetailSelectVariantEvent extends ProductDetailEvent {
  final String? size;
  final String? color;

  const ProductDetailSelectVariantEvent({this.size, this.color});

  @override
  List<Object?> get props => [size, color];
}

class ProductDetailChangeQuantityEvent extends ProductDetailEvent {
  final int quantity;

  const ProductDetailChangeQuantityEvent(this.quantity);

  @override
  List<Object?> get props => [quantity];
}

class ProductDetailAddToCartEvent extends ProductDetailEvent {
  const ProductDetailAddToCartEvent();
}

class ProductDetailToggleWishlistEvent extends ProductDetailEvent {
  const ProductDetailToggleWishlistEvent();
}

class ProductDetailSubmitReviewEvent extends ProductDetailEvent {
  final int rating;
  final String comment;

  const ProductDetailSubmitReviewEvent({
    required this.rating,
    required this.comment,
  });

  @override
  List<Object?> get props => [rating, comment];
}