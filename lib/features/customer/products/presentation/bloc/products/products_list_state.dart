import 'package:equatable/equatable.dart';
import '../../../../../admin/products/domain/entities/product_entity.dart';

enum ProductsListStatus { initial, loading, loaded, error }

class ProductsListState extends Equatable {
  final ProductsListStatus status;
  final String type;
  final List<ProductEntity> products;
  final String errorMessage;
  final bool isRefreshing;

  const ProductsListState({
    this.status = ProductsListStatus.initial,
    this.type = '',
    this.products = const [],
    this.errorMessage = '',
    this.isRefreshing = false,
  });

  ProductsListState copyWith({
    ProductsListStatus? status,
    String? type,
    List<ProductEntity>? products,
    String? errorMessage,
    bool? isRefreshing,
  }) {
    return ProductsListState(
      status: status ?? this.status,
      type: type ?? this.type,
      products: products ?? this.products,
      errorMessage: errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [status, type, products, errorMessage, isRefreshing];
}