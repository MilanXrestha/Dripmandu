import 'package:equatable/equatable.dart';
import '../../../../admin/wishlist/domain/entities/wishlist_entity.dart';

/// Base class for all wishlist-related events
abstract class WishlistEvent extends Equatable {
  const WishlistEvent();

  @override
  List<Object?> get props => [];
}

/// Event to trigger initial wishlist load
class WishlistLoadEvent extends WishlistEvent {
  const WishlistLoadEvent();
}

/// Event to refresh wishlist data
/// Typically triggered by pull-to-refresh gesture
class WishlistRefreshEvent extends WishlistEvent {
  const WishlistRefreshEvent();
}

/// Event to toggle product in/out of wishlist
/// Handles both addition and removal based on current state
class WishlistToggleEvent extends WishlistEvent {
  final String productId;

  const WishlistToggleEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

/// Event to remove specific item from wishlist
class WishlistRemoveEvent extends WishlistEvent {
  final String itemId;

  const WishlistRemoveEvent(this.itemId);

  @override
  List<Object?> get props => [itemId];
}

/// Event to clear all items from wishlist
class WishlistClearEvent extends WishlistEvent {
  const WishlistClearEvent();
}

/// Event triggered when wishlist item is tapped
/// Used for navigation and analytics
class WishlistItemTappedEvent extends WishlistEvent {
  final String productId;
  final String productName;

  const WishlistItemTappedEvent({
    required this.productId,
    required this.productName,
  });

  @override
  List<Object?> get props => [productId, productName];
}

/// Event to handle background sync completion
/// Updates state with synchronized data from backend
class WishlistSyncCompleteEvent extends WishlistEvent {
  final WishlistEntity wishlist;

  const WishlistSyncCompleteEvent(this.wishlist);

  @override
  List<Object?> get props => [wishlist];
}
