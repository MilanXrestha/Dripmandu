import 'package:equatable/equatable.dart';
import '../../../../../admin/products/domain/entities/product_entity.dart';

enum ProductDetailStatus { initial, loading, loaded, error }
enum SubmitReviewStatus { initial, submitting, success, error }

class ProductDetailState extends Equatable {
  final ProductDetailStatus status;
  final ProductEntity? product;
  final String? selectedSize;
  final String? selectedColor;
  final String? selectedVariantId;
  final int quantity;
  final double currentPrice;
  final int availableStock;
  final String errorMessage;
  final bool isAddingToCart;
  final bool isTogglingWishlist;
  final SubmitReviewStatus submitReviewStatus;
  final String reviewErrorMessage;

  const ProductDetailState({
    this.status = ProductDetailStatus.initial,
    this.product,
    this.selectedSize,
    this.selectedColor,
    this.selectedVariantId,
    this.quantity = 1,
    this.currentPrice = 0.0,
    this.availableStock = 0,
    this.errorMessage = '',
    this.isAddingToCart = false,
    this.isTogglingWishlist = false,
    this.submitReviewStatus = SubmitReviewStatus.initial,
    this.reviewErrorMessage = '',
  });

  ProductDetailState copyWith({
    ProductDetailStatus? status,
    ProductEntity? product,
    String? selectedSize,
    String? selectedColor,
    String? selectedVariantId,
    int? quantity,
    double? currentPrice,
    int? availableStock,
    String? errorMessage,
    bool? isAddingToCart,
    bool? isTogglingWishlist,
    SubmitReviewStatus? submitReviewStatus,
    String? reviewErrorMessage,
  }) {
    return ProductDetailState(
      status: status ?? this.status,
      product: product ?? this.product,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedVariantId: selectedVariantId ?? this.selectedVariantId,
      quantity: quantity ?? this.quantity,
      currentPrice: currentPrice ?? this.currentPrice,
      availableStock: availableStock ?? this.availableStock,
      errorMessage: errorMessage ?? this.errorMessage,
      isAddingToCart: isAddingToCart ?? this.isAddingToCart,
      isTogglingWishlist: isTogglingWishlist ?? this.isTogglingWishlist,
      submitReviewStatus: submitReviewStatus ?? this.submitReviewStatus,
      reviewErrorMessage: reviewErrorMessage ?? this.reviewErrorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    product,
    selectedSize,
    selectedColor,
    selectedVariantId,
    quantity,
    currentPrice,
    availableStock,
    errorMessage,
    isAddingToCart,
    isTogglingWishlist,
    submitReviewStatus,
    reviewErrorMessage,
  ];
}