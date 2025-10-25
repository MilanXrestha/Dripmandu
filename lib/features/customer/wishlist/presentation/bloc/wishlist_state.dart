import 'package:equatable/equatable.dart';
import '../../../../admin/wishlist/domain/entities/wishlist_entity.dart';
import '../../data/models/wishlist_display_item.dart';

/// Enumeration of possible wishlist loading states
enum WishlistStatus { initial, loading, loaded, error }

/// Immutable state class for wishlist feature
/// Contains wishlist data, display items, and loading status
class WishlistState extends Equatable {
  final WishlistStatus status;
  final WishlistEntity wishlist;
  final List<WishlistDisplayItem> displayItems;
  final String errorMessage;
  final bool isRefreshing;

  const WishlistState({
    this.status = WishlistStatus.initial,
    this.wishlist = const WishlistEntity(
      id: '',
      userId: '',
      items: [],
      itemCount: 0,
    ),
    this.displayItems = const [],
    this.errorMessage = '',
    this.isRefreshing = false,
  });

  /// Creates a copy of current state with optional property updates
  WishlistState copyWith({
    WishlistStatus? status,
    WishlistEntity? wishlist,
    List<WishlistDisplayItem>? displayItems,
    String? errorMessage,
    bool? isRefreshing,
  }) {
    return WishlistState(
      status: status ?? this.status,
      wishlist: wishlist ?? this.wishlist,
      displayItems: displayItems ?? this.displayItems,
      errorMessage: errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  /// Checks if a specific product is in the wishlist
  bool isProductInWishlist(String productId) {
    return wishlist.items.any((item) => item.productId == productId);
  }

  @override
  List<Object?> get props => [
    status,
    wishlist,
    displayItems,
    errorMessage,
    isRefreshing,
  ];
}
