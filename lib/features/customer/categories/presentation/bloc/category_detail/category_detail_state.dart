import 'package:equatable/equatable.dart';
import '../../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../../admin/categories/domain/entities/category_entity.dart';

enum CategoryDetailStatus { initial, loading, loaded, error }

class CategoryDetailState extends Equatable {
  final CategoryDetailStatus status;
  final CategoryEntity? category;
  final List<ProductEntity> products;
  final String errorMessage;
  final bool isRefreshing;

  const CategoryDetailState({
    this.status = CategoryDetailStatus.initial,
    this.category,
    this.products = const [],
    this.errorMessage = '',
    this.isRefreshing = false,
  });

  CategoryDetailState copyWith({
    CategoryDetailStatus? status,
    CategoryEntity? category,
    List<ProductEntity>? products,
    String? errorMessage,
    bool? isRefreshing,
  }) {
    return CategoryDetailState(
      status: status ?? this.status,
      category: category ?? this.category,
      products: products ?? this.products,
      errorMessage: errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [status, category, products, errorMessage, isRefreshing];
}