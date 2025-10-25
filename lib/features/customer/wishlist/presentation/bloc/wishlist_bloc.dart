import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import '../../../../admin/wishlist/domain/entities/wishlist_entity.dart';
import '../../../../admin/wishlist/domain/usecases/wishlist_usecases.dart';
import '../../../home/domain/usecases/customer_product_usecases.dart';
import '../../data/models/wishlist_display_item.dart';
import 'wishlist_event.dart';
import 'wishlist_state.dart';

/// Business logic component for managing wishlist operations
/// Handles loading, adding, removing, and syncing wishlist items
/// Implements optimistic UI updates with background synchronization
class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  final WishlistUseCases wishlistUseCases;
  final CustomerProductUseCases productUseCases;

  WishlistBloc({required this.wishlistUseCases, required this.productUseCases})
    : super(const WishlistState()) {
    on<WishlistLoadEvent>(_onLoad);
    on<WishlistRefreshEvent>(_onRefresh);
    on<WishlistToggleEvent>(_onToggle);
    on<WishlistRemoveEvent>(_onRemove);
    on<WishlistClearEvent>(_onClear);
    on<WishlistItemTappedEvent>(_onItemTapped);
    on<WishlistSyncCompleteEvent>(_onSyncComplete);
  }

  /// Handles initial wishlist load event
  /// Prevents multiple simultaneous loading operations
  Future<void> _onLoad(
    WishlistLoadEvent event,
    Emitter<WishlistState> emit,
  ) async {
    if (state.status == WishlistStatus.loading) return;

    emit(state.copyWith(status: WishlistStatus.loading));
    await _loadWishlist(emit);
  }

  /// Handles wishlist refresh event
  /// Used for pull-to-refresh functionality
  Future<void> _onRefresh(
    WishlistRefreshEvent event,
    Emitter<WishlistState> emit,
  ) async {
    await _loadWishlist(emit);
  }

  /// Handles toggling product in/out of wishlist
  /// Implements optimistic UI updates with background synchronization
  /// Provides haptic feedback for better user experience
  Future<void> _onToggle(
    WishlistToggleEvent event,
    Emitter<WishlistState> emit,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    // Validate user authentication
    if (user == null) {
      emit(state.copyWith(errorMessage: 'Please login to use wishlist'));
      return;
    }

    // Provide haptic feedback
    HapticFeedback.lightImpact();

    final isCurrentlyInWishlist = state.wishlist.items.any(
      (item) => item.productId == event.productId,
    );

    if (isCurrentlyInWishlist) {
      // Capture item before removal for background sync
      final itemToRemove = state.wishlist.items.firstWhere(
        (item) => item.productId == event.productId,
      );

      // Remove from local state immediately for optimistic UI
      final updatedItems = state.wishlist.items
          .where((item) => item.productId != event.productId)
          .toList();

      final newWishlist = WishlistEntity(
        id: state.wishlist.id,
        userId: state.wishlist.userId,
        items: updatedItems,
        itemCount: updatedItems.length,
      );

      // Update display items for UI
      final updatedDisplayItems = state.displayItems
          .where((item) => item.productId != event.productId)
          .toList();

      emit(
        state.copyWith(
          wishlist: newWishlist,
          displayItems: updatedDisplayItems,
          status: WishlistStatus.loaded,
          errorMessage: '',
        ),
      );

      // Sync removal with backend in background
      _syncRemovalInBackground(
        userId: user.uid,
        itemToRemove: itemToRemove,
        emit: emit,
      );
    } else {
      // Add to wishlist flow
      try {
        // Fetch full product details for display
        final product = await productUseCases.getProductById(event.productId);

        // Create temporary wishlist item with local ID
        final newItem = WishlistItemEntity(
          id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          productId: product.id,
          name: product.nameEn,
          price: product.price,
          discountPrice: product.discountPrice,
          imageUrl: product.images.isNotEmpty
              ? product.images.first.imageUrl
              : '',
        );

        // Update local wishlist state
        final updatedItems = List<WishlistItemEntity>.from(state.wishlist.items)
          ..add(newItem);

        final newWishlist = WishlistEntity(
          id: state.wishlist.id,
          userId: state.wishlist.userId,
          items: updatedItems,
          itemCount: updatedItems.length,
        );

        // Create enriched display item with full product data
        final newDisplayItem = WishlistDisplayItem(
          wishlistItem: newItem,
          product: product,
        );

        final updatedDisplayItems = List<WishlistDisplayItem>.from(
          state.displayItems,
        )..add(newDisplayItem);

        emit(
          state.copyWith(
            wishlist: newWishlist,
            displayItems: updatedDisplayItems,
            status: WishlistStatus.loaded,
            errorMessage: '',
          ),
        );

        // Sync addition with backend in background
        _syncAdditionInBackground(
          userId: user.uid,
          productId: event.productId,
          emit: emit,
        );
      } catch (e) {
        return;
      }
    }
  }

  /// Syncs item removal with backend asynchronously
  /// Reloads wishlist from server if sync fails to maintain consistency
  void _syncRemovalInBackground({
    required String userId,
    required WishlistItemEntity itemToRemove,
    required Emitter<WishlistState> emit,
  }) async {
    try {
      // Skip backend sync for temporary items
      if (!itemToRemove.id.startsWith('temp_')) {
        final success = await wishlistUseCases.removeFromWishlist(
          userId,
          itemToRemove.id,
        );

        // Reload from server if backend sync fails
        if (!success) {
          await _loadWishlist(emit, showError: false);
        }
      }
    } catch (e) {
      // Reload from server to restore correct state on error
      await _loadWishlist(emit, showError: false);
    }
  }

  /// Syncs item addition with backend asynchronously
  /// Updates temporary item ID with real backend ID after successful sync
  void _syncAdditionInBackground({
    required String userId,
    required String productId,
    required Emitter<WishlistState> emit,
  }) async {
    try {
      final wishlistItem = await wishlistUseCases.addToWishlist(
        userId,
        productId,
      );

      // Replace temporary ID with real backend ID
      final updatedItems = state.wishlist.items.map((item) {
        if (item.productId == productId && item.id.startsWith('temp_')) {
          return WishlistItemEntity(
            id: wishlistItem.id,
            productId: item.productId,
            name: item.name,
            price: item.price,
            discountPrice: item.discountPrice,
            imageUrl: item.imageUrl,
          );
        }
        return item;
      }).toList();

      final updatedWishlist = WishlistEntity(
        id: state.wishlist.id,
        userId: state.wishlist.userId,
        items: updatedItems,
        itemCount: updatedItems.length,
      );

      emit(state.copyWith(wishlist: updatedWishlist, errorMessage: ''));
    } catch (e) {
      // Reload from server to restore correct state on error
      await _loadWishlist(emit, showError: false);
    }
  }

  /// Handles wishlist sync completion event
  /// Updates state with synchronized wishlist data
  Future<void> _onSyncComplete(
    WishlistSyncCompleteEvent event,
    Emitter<WishlistState> emit,
  ) async {
    emit(state.copyWith(wishlist: event.wishlist, errorMessage: ''));
  }

  /// Handles removal of specific wishlist item
  /// Implements optimistic UI with background sync
  Future<void> _onRemove(
    WishlistRemoveEvent event,
    Emitter<WishlistState> emit,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Provide medium haptic feedback for removal action
    HapticFeedback.mediumImpact();

    // Capture item before removal for background sync
    final itemToRemove = state.wishlist.items
        .where((item) => item.id == event.itemId)
        .firstOrNull;

    if (itemToRemove == null) {
      return;
    }

    // Update UI immediately for optimistic response
    final updatedItems = state.wishlist.items
        .where((item) => item.id != event.itemId)
        .toList();

    final newWishlist = WishlistEntity(
      id: state.wishlist.id,
      userId: state.wishlist.userId,
      items: updatedItems,
      itemCount: updatedItems.length,
    );

    final updatedDisplayItems = state.displayItems
        .where((item) => item.id != event.itemId)
        .toList();

    emit(
      state.copyWith(
        wishlist: newWishlist,
        displayItems: updatedDisplayItems,
        errorMessage: '',
      ),
    );

    // Sync removal with backend
    try {
      // Skip backend sync for temporary items
      if (!event.itemId.startsWith('temp_')) {
        final success = await wishlistUseCases.removeFromWishlist(
          user.uid,
          event.itemId,
        );

        // Reload if backend sync fails
        if (!success) {
          await _loadWishlist(emit, showError: false);
        }
      }
    } catch (e) {
      // Reload from server on error
      await _loadWishlist(emit, showError: false);
    }
  }

  /// Handles clearing entire wishlist
  /// Implements optimistic UI with rollback on failure
  Future<void> _onClear(
    WishlistClearEvent event,
    Emitter<WishlistState> emit,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Provide heavy haptic feedback for clear action
    HapticFeedback.heavyImpact();

    // Store previous state for potential rollback
    final previousWishlist = state.wishlist;
    final previousDisplayItems = state.displayItems;

    // Clear UI immediately for optimistic response
    emit(
      state.copyWith(
        wishlist: WishlistEntity(
          id: state.wishlist.id,
          userId: user.uid,
          items: const [],
          itemCount: 0,
        ),
        displayItems: const [],
        errorMessage: '',
      ),
    );

    try {
      final success = await wishlistUseCases.clearWishlist(user.uid);

      // Rollback to previous state if backend operation fails
      if (!success) {
        emit(
          state.copyWith(
            wishlist: previousWishlist,
            displayItems: previousDisplayItems,
            errorMessage: 'Failed to clear wishlist',
          ),
        );
      }
    } catch (e) {
      // Rollback to previous state on error
      emit(
        state.copyWith(
          wishlist: previousWishlist,
          displayItems: previousDisplayItems,
          errorMessage: 'Failed to clear wishlist',
        ),
      );
    }
  }

  /// Handles wishlist item tap event
  /// Currently used for analytics/logging purposes
  void _onItemTapped(
    WishlistItemTappedEvent event,
    Emitter<WishlistState> emit,
  ) {
    // Item tapped - can be used for analytics
  }

  /// Loads wishlist data from backend
  /// Enriches wishlist items with full product details
  /// Handles both authenticated and unauthenticated states
  Future<void> _loadWishlist(
    Emitter<WishlistState> emit, {
    bool showError = true,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      // Return empty wishlist for unauthenticated users
      if (user == null) {
        emit(
          state.copyWith(
            status: WishlistStatus.loaded,
            wishlist: const WishlistEntity(
              id: '',
              userId: '',
              items: [],
              itemCount: 0,
            ),
            displayItems: const [],
            errorMessage: '',
          ),
        );
        return;
      }

      // Fetch wishlist from backend
      final wishlist = await wishlistUseCases.getUserWishlist(user.uid);

      // Enrich wishlist items with full product data
      final displayItems = await _enrichWithProducts(wishlist.items);

      emit(
        state.copyWith(
          status: WishlistStatus.loaded,
          wishlist: wishlist,
          displayItems: displayItems,
          errorMessage: '',
        ),
      );
    } catch (e) {
      if (showError) {
        emit(
          state.copyWith(
            status: WishlistStatus.error,
            errorMessage: e.toString(),
          ),
        );
      }
    }
  }

  /// Enriches wishlist items with complete product information
  /// Fetches full product details for each wishlist item
  /// Skips items that fail to load to prevent blocking entire wishlist
  Future<List<WishlistDisplayItem>> _enrichWithProducts(
    List<WishlistItemEntity> items,
  ) async {
    final displayItems = <WishlistDisplayItem>[];

    for (var item in items) {
      try {
        // Fetch complete product details
        final product = await productUseCases.getProductById(item.productId);

        displayItems.add(
          WishlistDisplayItem(wishlistItem: item, product: product),
        );
      } catch (e) {
        // Skip items that fail to load
      }
    }

    return displayItems;
  }
}
