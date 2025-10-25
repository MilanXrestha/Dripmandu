import 'package:equatable/equatable.dart';
import '../../domain/entities/product_entity.dart';

/// Base class for all product-related events.
///
/// These events are dispatched to the ProductBloc to trigger state changes.
abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load all products, typically used on initial load.
class LoadProductsEvent extends ProductEvent {}

/// Event to refresh all products from the API, ignoring cache.
class RefreshProductsEvent extends ProductEvent {}

/// Event to search through products using the provided query.
class SearchProductsEvent extends ProductEvent {
  final String query;

  const SearchProductsEvent({required this.query});

  @override
  List<Object?> get props => [query];
}

/// Event to clear current search and show all products.
class ClearSearchEvent extends ProductEvent {}

/// Event to fetch a specific product by its ID.
class GetProductEvent extends ProductEvent {
  final String id;

  const GetProductEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Event to add a new product.
class AddProductEvent extends ProductEvent {
  final ProductEntity product;

  const AddProductEvent({required this.product});

  @override
  List<Object?> get props => [product];
}

/// Event to update an existing product.
class UpdateProductEvent extends ProductEvent {
  final ProductEntity product;

  const UpdateProductEvent({required this.product});

  @override
  List<Object?> get props => [product];
}

/// Event to delete a product by its ID.
class DeleteProductEvent extends ProductEvent {
  final String id;

  const DeleteProductEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Event to filter products by category.
class FilterProductsByCategoryEvent extends ProductEvent {
  final String categoryId;

  const FilterProductsByCategoryEvent({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

/// Event to set products directly in the bloc.
///
/// Typically used when products are fetched from another source
/// like the AdminDataBloc.
class SetProductsEvent extends ProductEvent {
  final List<ProductEntity> products;

  const SetProductsEvent(this.products);

  @override
  List<Object?> get props => [products];
}