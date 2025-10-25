import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../home/domain/usecases/customer_product_usecases.dart';
import '../../../../../admin/cart/domain/usecases/cart_usecases.dart';
import '../../../../../admin/wishlist/domain/usecases/wishlist_usecases.dart';
import '../../../domain/usecases/customer_review_usecases.dart';
import '../../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../../main/presentation/bloc/customer_data_event.dart';
import 'product_detail_event.dart';
import 'product_detail_state.dart';

class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final CustomerProductUseCases productUseCases;
  final CartUseCases cartUseCases;
  final WishlistUseCases wishlistUseCases;
  final CustomerReviewUseCases reviewUseCases;
  final CustomerDataBloc customerDataBloc;

  ProductDetailBloc({
    required this.productUseCases,
    required this.cartUseCases,
    required this.wishlistUseCases,
    required this.reviewUseCases,
    required this.customerDataBloc,
  }) : super(const ProductDetailState()) {
    on<ProductDetailLoadEvent>(_onLoad);
    on<ProductDetailSelectVariantEvent>(_onSelectVariant);
    on<ProductDetailChangeQuantityEvent>(_onChangeQuantity);
    on<ProductDetailAddToCartEvent>(_onAddToCart);
    on<ProductDetailToggleWishlistEvent>(_onToggleWishlist);
    on<ProductDetailSubmitReviewEvent>(_onSubmitReview);
  }

  Future<void> _onLoad(
      ProductDetailLoadEvent event,
      Emitter<ProductDetailState> emit,
      ) async {
    emit(state.copyWith(status: ProductDetailStatus.loading));

    try {
      final product = await productUseCases.getProductById(event.productId);

      // Calculate initial price and stock
      final basePrice = product.discountPrice ?? product.price;

      emit(state.copyWith(
        status: ProductDetailStatus.loaded,
        product: product,
        currentPrice: basePrice,
        availableStock: product.stockQuantity,
      ));

      // Cache product reviews in CustomerDataBloc (this also triggers can review check)
      customerDataBloc.add(CacheProductReviewsEvent(product.id));
    } catch (e) {
      emit(state.copyWith(
        status: ProductDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onSelectVariant(
      ProductDetailSelectVariantEvent event,
      Emitter<ProductDetailState> emit,
      ) {
    if (state.product == null) return;

    final product = state.product!;

    // Find matching variant
    final variant = product.variants.firstWhere(
          (v) =>
      (event.size == null || v.size == event.size) &&
          (event.color == null || v.color == event.color),
      orElse: () => product.variants.isNotEmpty
          ? product.variants.first
          : ProductVariantEntity.empty(),
    );

    // Calculate price with variant adjustment
    final basePrice = product.discountPrice ?? product.price;
    final adjustedPrice = basePrice + (variant.priceAdjustment);

    emit(state.copyWith(
      selectedSize: event.size ?? state.selectedSize,
      selectedColor: event.color ?? state.selectedColor,
      selectedVariantId: variant.id.isNotEmpty ? variant.id : null,
      currentPrice: adjustedPrice,
      availableStock: variant.id.isNotEmpty
          ? variant.stockQuantity
          : product.stockQuantity,
      quantity: 1, // Reset quantity when variant changes
    ));
  }

  void _onChangeQuantity(
      ProductDetailChangeQuantityEvent event,
      Emitter<ProductDetailState> emit,
      ) {
    if (event.quantity < 1) return;
    if (event.quantity > state.availableStock) return;

    emit(state.copyWith(quantity: event.quantity));
  }

  Future<void> _onAddToCart(
      ProductDetailAddToCartEvent event,
      Emitter<ProductDetailState> emit,
      ) async {
    if (state.product == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      emit(state.copyWith(
        errorMessage: 'Please login to add items to cart',
      ));
      return;
    }

    emit(state.copyWith(isAddingToCart: true));

    try {
      await cartUseCases.addToCart(
        user.uid,
        state.product!.id,
        state.selectedVariantId,
        state.quantity,
      );

      emit(state.copyWith(
        isAddingToCart: false,
        errorMessage: 'Added to cart successfully!',
      ));
    } catch (e) {
      emit(state.copyWith(
        isAddingToCart: false,
        errorMessage: 'Failed to add to cart: $e',
      ));
    }
  }

  Future<void> _onToggleWishlist(
      ProductDetailToggleWishlistEvent event,
      Emitter<ProductDetailState> emit,
      ) async {
    if (state.product == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      emit(state.copyWith(
        errorMessage: 'Please login to use wishlist',
      ));
      return;
    }

    emit(state.copyWith(isTogglingWishlist: true));

    try {
      // Check if already in wishlist
      final wishlist = await wishlistUseCases.getUserWishlist(user.uid);
      final isInWishlist = wishlist.items
          .any((item) => item.productId == state.product!.id);

      if (isInWishlist) {
        // Remove from wishlist
        final item = wishlist.items.firstWhere(
              (item) => item.productId == state.product!.id,
        );
        await wishlistUseCases.removeFromWishlist(user.uid, item.id);
      } else {
        // Add to wishlist
        await wishlistUseCases.addToWishlist(user.uid, state.product!.id);
      }

      emit(state.copyWith(
        isTogglingWishlist: false,
        errorMessage: isInWishlist
            ? 'Removed from wishlist'
            : 'Added to wishlist',
      ));
    } catch (e) {
      emit(state.copyWith(
        isTogglingWishlist: false,
        errorMessage: 'Failed to update wishlist: $e',
      ));
    }
  }

  Future<void> _onSubmitReview(
      ProductDetailSubmitReviewEvent event,
      Emitter<ProductDetailState> emit,
      ) async {
    if (state.product == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      emit(state.copyWith(
        submitReviewStatus: SubmitReviewStatus.error,
        reviewErrorMessage: 'Please login to submit a review',
      ));
      return;
    }

    emit(state.copyWith(submitReviewStatus: SubmitReviewStatus.submitting));

    try {
      await reviewUseCases.submitReview(
        userId: user.uid,
        productId: state.product!.id,
        rating: event.rating,
        commentEn: event.comment,
        commentNp: null,
      );

      emit(state.copyWith(
        submitReviewStatus: SubmitReviewStatus.success,
        reviewErrorMessage: 'Review submitted successfully!',
      ));

      // Refresh product reviews in CustomerDataBloc (this also rechecks can review)
      customerDataBloc.add(RefreshProductReviewsEvent(state.product!.id));
    } catch (e) {
      emit(state.copyWith(
        submitReviewStatus: SubmitReviewStatus.error,
        reviewErrorMessage: e.toString(),
      ));
    }
  }
}