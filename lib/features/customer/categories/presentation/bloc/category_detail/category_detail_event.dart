import 'package:equatable/equatable.dart';

abstract class CategoryDetailEvent extends Equatable {
  const CategoryDetailEvent();

  @override
  List<Object?> get props => [];
}

class CategoryDetailLoadEvent extends CategoryDetailEvent {
  final String categoryId;

  const CategoryDetailLoadEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class CategoryDetailRefreshEvent extends CategoryDetailEvent {
  final String categoryId;

  const CategoryDetailRefreshEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class CategoryProductTappedEvent extends CategoryDetailEvent {
  final String productId;
  final String productName;

  const CategoryProductTappedEvent({
    required this.productId,
    required this.productName,
  });

  @override
  List<Object?> get props => [productId, productName];
}