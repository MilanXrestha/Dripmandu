import 'package:equatable/equatable.dart';

class WishlistItemEntity extends Equatable {
  final String id;
  final String productId;
  final String name;
  final double price;
  final double? discountPrice;
  final String imageUrl;

  const WishlistItemEntity({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    this.discountPrice,
    required this.imageUrl,
  });

  @override
  List<Object?> get props => [id, productId, name, price, discountPrice, imageUrl];
}

class WishlistEntity extends Equatable {
  final String id;
  final String userId;
  final List<WishlistItemEntity> items;
  final int itemCount;

  const WishlistEntity({
    required this.id,
    required this.userId,
    required this.items,
    required this.itemCount,
  });

  @override
  List<Object?> get props => [id, userId, items, itemCount];
}