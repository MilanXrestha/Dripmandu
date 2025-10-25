import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import '../../../../admin/cart/domain/entities/cart_entity.dart';
import '../../../../admin/cart/domain/usecases/cart_usecases.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../home/domain/usecases/customer_product_usecases.dart';
import '../../data/models/cart_display_item.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartUseCases cartUseCases;
  final CustomerProductUseCases productUseCases;

  CartBloc({
    required this.cartUseCases,
    required this.productUseCases,
  }) : super(const CartState()) {
    on<CartLoadEvent>(_onLoad);
    on<CartRefreshEvent>(_onRefresh);
    on<CartForceRefreshEvent>(_onForceRefresh); // NEW
    on<CartAddItemEvent>(_onAddItem);
    on<CartUpdateQuantityEvent>(_onUpdateQuantity);
    on<CartRemoveItemEvent>(_onRemove);
    on<CartClearEvent>(_onClear);
    on<CartItemTappedEvent>(_onItemTapped);
  }

  Future<void> _onLoad(
      CartLoadEvent event,
      Emitter<CartState> emit,
      ) async {
    if (state.status == CartStatus.loading) return;

    emit(state.copyWith(status: CartStatus.loading));
    await _loadCart(emit);
  }

  Future<void> _onRefresh(
      CartRefreshEvent event,
      Emitter<CartState> emit,
      ) async {
    await _loadCart(emit);
  }

  // NEW: Force refresh - clears cache first
  Future<void> _onForceRefresh(
      CartForceRefreshEvent event,
      Emitter<CartState> emit,
      ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      
      emit(state.copyWith(status: CartStatus.loading));

      final cart = await cartUseCases.forceRefreshCart(user.uid);

      final displayItems = await _enrichWithProducts(cart.items);

      emit(state.copyWith(
        status: CartStatus.loaded,
        cart: cart,
        displayItems: displayItems,
        errorMessage: '',
      ));

      
    } catch (e) {
      
      emit(state.copyWith(
        status: CartStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onAddItem(
      CartAddItemEvent event,
      Emitter<CartState> emit,
      ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      emit(state.copyWith(
        errorMessage: 'Please login to add items to cart',
      ));
      return;
    }

    HapticFeedback.lightImpact();
    

    try {
      final product = await productUseCases.getProductById(event.productId);

      final existingIndex = state.cart.items.indexWhere(
            (item) {
          final sameProduct = item.productId == event.productId;
          final sameVariant = item.variantId == event.variantId;
          final sameSize = item.size == event.size;
          final sameColor = item.color == event.color;

          return sameProduct && sameVariant && sameSize && sameColor;
        },
      );

      List<CartItemEntity> updatedItems;

      if (existingIndex >= 0) {
        
        final existingItem = state.cart.items[existingIndex];
        final newQuantity = existingItem.quantity + event.quantity;

        updatedItems = List<CartItemEntity>.from(state.cart.items);
        updatedItems[existingIndex] = CartItemEntity(
          id: existingItem.id,
          productId: existingItem.productId,
          variantId: existingItem.variantId,
          quantity: newQuantity,
          name: existingItem.name,
          price: existingItem.price,
          discountPrice: existingItem.discountPrice,
          imageUrl: existingItem.imageUrl,
          size: existingItem.size,
          color: existingItem.color,
          priceAdjustment: existingItem.priceAdjustment,
          unitPrice: existingItem.unitPrice,
          totalPrice: existingItem.unitPrice * newQuantity,
        );

        
      } else {
        
        final unitPrice = product.discountPrice ?? product.price;
        final totalPrice = unitPrice * event.quantity;

        final newItem = CartItemEntity(
          id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          productId: product.id,
          variantId: event.variantId,
          quantity: event.quantity,
          name: product.nameEn,
          price: product.price,
          discountPrice: product.discountPrice,
          imageUrl:
          product.images.isNotEmpty ? product.images.first.imageUrl : '',
          size: event.size,
          color: event.color,
          priceAdjustment: 0.0,
          unitPrice: unitPrice,
          totalPrice: totalPrice,
        );

        updatedItems = List<CartItemEntity>.from(state.cart.items)
          ..add(newItem);
        
      }

      final newTotal =
      updatedItems.fold(0.0, (sum, item) => sum + item.totalPrice);

      final newCart = CartEntity(
        id: state.cart.id,
        userId: state.cart.userId,
        items: updatedItems,
        total: newTotal,
        itemCount: updatedItems.length,
      );

      final displayItems = await _enrichWithProducts(updatedItems);

      emit(state.copyWith(
        cart: newCart,
        displayItems: displayItems,
        status: CartStatus.loaded,
        errorMessage: '',
      ));

      

      _syncAddInBackground(
        userId: user.uid,
        productId: event.productId,
        variantId: event.variantId,
        quantity: event.quantity,
        size: event.size,
        color: event.color,
        emit: emit,
      );
    } catch (e) {
      
      emit(state.copyWith(errorMessage: 'Failed to add to cart'));
    }
  }

  void _syncAddInBackground({
    required String userId,
    required String productId,
    String? variantId,
    required int quantity,
    String? size,
    String? color,
    required Emitter<CartState> emit,
  }) async {
    try {
      
      await cartUseCases.addToCart(userId, productId, variantId, quantity);
      

      if (!emit.isDone) {
        await _loadCart(emit, showError: false);
      }
    } catch (e) {
      
      if (!emit.isDone) {
        await _loadCart(emit, showError: false);
      }
    }
  }

  Future<void> _onUpdateQuantity(
      CartUpdateQuantityEvent event,
      Emitter<CartState> emit,
      ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    HapticFeedback.selectionClick();
    

    final itemIndex =
    state.cart.items.indexWhere((item) => item.id == event.itemId);
    if (itemIndex < 0) {
      
      return;
    }

    final existingItem = state.cart.items[itemIndex];
    final updatedItems = List<CartItemEntity>.from(state.cart.items);

    updatedItems[itemIndex] = CartItemEntity(
      id: existingItem.id,
      productId: existingItem.productId,
      variantId: existingItem.variantId,
      quantity: event.quantity,
      name: existingItem.name,
      price: existingItem.price,
      discountPrice: existingItem.discountPrice,
      imageUrl: existingItem.imageUrl,
      size: existingItem.size,
      color: existingItem.color,
      priceAdjustment: existingItem.priceAdjustment,
      unitPrice: existingItem.unitPrice,
      totalPrice: existingItem.unitPrice * event.quantity,
    );

    final newTotal =
    updatedItems.fold(0.0, (sum, item) => sum + item.totalPrice);

    final newCart = CartEntity(
      id: state.cart.id,
      userId: state.cart.userId,
      items: updatedItems,
      total: newTotal,
      itemCount: updatedItems.length,
    );

    final displayItems = await _enrichWithProducts(updatedItems);

    emit(state.copyWith(
      cart: newCart,
      displayItems: displayItems,
      errorMessage: '',
    ));

    

    try {
      if (!event.itemId.startsWith('temp_')) {
        final success = await cartUseCases.updateCartItem(
          user.uid,
          event.itemId,
          event.quantity,
        );

        if (success != null) {
          
        } else {
          
          if (!emit.isDone) {
            await _loadCart(emit, showError: false);
          }
        }
      }
    } catch (e) {
      
      if (!emit.isDone) {
        await _loadCart(emit, showError: false);
      }
    }
  }

  Future<void> _onRemove(
      CartRemoveItemEvent event,
      Emitter<CartState> emit,
      ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    HapticFeedback.mediumImpact();

    final itemToRemove = state.cart.items
        .where((item) => item.id == event.itemId)
        .firstOrNull;

    if (itemToRemove == null) {
      
      return;
    }

    

    final updatedItems =
    state.cart.items.where((item) => item.id != event.itemId).toList();

    final newTotal =
    updatedItems.fold(0.0, (sum, item) => sum + item.totalPrice);

    final newCart = CartEntity(
      id: state.cart.id,
      userId: state.cart.userId,
      items: updatedItems,
      total: newTotal,
      itemCount: updatedItems.length,
    );

    final updatedDisplayItems =
    state.displayItems.where((item) => item.id != event.itemId).toList();

    emit(state.copyWith(
      cart: newCart,
      displayItems: updatedDisplayItems,
      errorMessage: '',
    ));

    

    try {
      if (!event.itemId.startsWith('temp_')) {
        

        final success =
        await cartUseCases.removeCartItem(user.uid, event.itemId);

        if (success) {
          
        } else {
          
          if (!emit.isDone) {
            await _loadCart(emit, showError: false);
          }
        }
      } else {
        
      }
    } catch (e) {
      
      if (!emit.isDone) {
        await _loadCart(emit, showError: false);
      }
    }
  }

  Future<void> _onClear(
      CartClearEvent event,
      Emitter<CartState> emit,
      ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    HapticFeedback.heavyImpact();

    final previousCart = state.cart;
    final previousDisplayItems = state.displayItems;

    emit(state.copyWith(
      cart: CartEntity(
        id: state.cart.id,
        userId: user.uid,
        items: const [],
        total: 0.0,
        itemCount: 0,
      ),
      displayItems: const [],
      errorMessage: '',
    ));

    

    try {
      
      final success = await cartUseCases.clearCart(user.uid);

      if (success) {
        
      } else {
        
        emit(state.copyWith(
          cart: previousCart,
          displayItems: previousDisplayItems,
          errorMessage: 'Failed to clear cart',
        ));
      }
    } catch (e) {
      
      emit(state.copyWith(
        cart: previousCart,
        displayItems: previousDisplayItems,
        errorMessage: 'Failed to clear cart',
      ));
    }
  }

  void _onItemTapped(
      CartItemTappedEvent event,
      Emitter<CartState> emit,
      ) {
    
  }

  Future<void> _loadCart(
      Emitter<CartState> emit, {
        bool showError = true,
      }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (!emit.isDone) {
          emit(state.copyWith(
            status: CartStatus.loaded,
            cart: const CartEntity(
              id: '',
              userId: '',
              items: [],
              total: 0.0,
              itemCount: 0,
            ),
            displayItems: const [],
            errorMessage: '',
          ));
        }
        return;
      }

      

      final cart = await cartUseCases.getUserCart(user.uid);
      

      final displayItems = await _enrichWithProducts(cart.items);
      

      if (!emit.isDone) {
        emit(state.copyWith(
          status: CartStatus.loaded,
          cart: cart,
          displayItems: displayItems,
          errorMessage: '',
        ));
      } else {
        
      }
    } catch (e) {
      
      if (showError && !emit.isDone) {
        emit(state.copyWith(
          status: CartStatus.error,
          errorMessage: e.toString(),
        ));
      }
    }
  }

  Future<List<CartDisplayItem>> _enrichWithProducts(
      List<CartItemEntity> items,
      ) async {
    final displayItems = <CartDisplayItem>[];

    for (var item in items) {
      try {
        final product = await productUseCases.getProductById(item.productId);

        displayItems.add(CartDisplayItem(
          cartItem: item,
          product: product,
        ));
      } catch (e) {
        
      }
    }

    return displayItems;
  }
}