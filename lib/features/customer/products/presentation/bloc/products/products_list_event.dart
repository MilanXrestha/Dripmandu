import 'package:equatable/equatable.dart';

abstract class ProductsListEvent extends Equatable {
  const ProductsListEvent();

  @override
  List<Object?> get props => [];
}

class ProductsListLoadEvent extends ProductsListEvent {
  final String type;

  const ProductsListLoadEvent(this.type);

  @override
  List<Object?> get props => [type];
}

class ProductsListRefreshEvent extends ProductsListEvent {
  final String type;

  const ProductsListRefreshEvent(this.type);

  @override
  List<Object?> get props => [type];
}

class ProductTappedEvent extends ProductsListEvent {
  final String productId;
  final String productName;

  const ProductTappedEvent({
    required this.productId,
    required this.productName,
  });

  @override
  List<Object?> get props => [productId, productName];
}