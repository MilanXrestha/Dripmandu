import 'dart:math';
import '../../../../../generated/protos/wishlist.pb.dart';
import '../../domain/entities/wishlist_entity.dart';

class WishlistItemModel extends WishlistItemEntity {
  final WishlistItem? protoWishlistItem;

  const WishlistItemModel({
    required super.id,
    required super.productId,
    required super.name,
    required super.price,
    super.discountPrice,
    required super.imageUrl,
    this.protoWishlistItem,
  });

  factory WishlistItemModel.fromProto(WishlistItem pb) {
    return WishlistItemModel(
      id: pb.id,
      productId: pb.productId,
      name: pb.name,
      price: pb.price,
      discountPrice: pb.discountPrice != 0 ? pb.discountPrice : null,
      imageUrl: pb.imageUrl,
      protoWishlistItem: pb,
    );
  }

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    return WishlistItemModel(
      id: json['id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: json['discount_price'] != null
          ? (json['discount_price']).toDouble()
          : null,
      imageUrl: json['image_url'] ?? '',
      protoWishlistItem: null,
    );
  }

  // Add toJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'name': name,
      'price': price,
      'discount_price': discountPrice,
      'image_url': imageUrl,
    };
  }

  bool get hasCompleteData {
    return name.isNotEmpty && price > 0 && imageUrl.isNotEmpty;
  }

  WishlistItemModel mergeWith(WishlistItemModel other) {
    return WishlistItemModel(
      id: other.id.isNotEmpty ? other.id : id,
      productId: productId,
      name: name.isNotEmpty ? name : other.name,
      price: price > 0 ? price : other.price,
      discountPrice: discountPrice ?? other.discountPrice,
      imageUrl: imageUrl.isNotEmpty ? imageUrl : other.imageUrl,
      protoWishlistItem: other.protoWishlistItem,
    );
  }

  WishlistItem toProto() {
    if (protoWishlistItem != null) return protoWishlistItem!;

    final pb = WishlistItem();
    pb.id = id;
    pb.productId = productId;
    pb.name = name;
    pb.price = price;
    pb.discountPrice = discountPrice ?? 0.0;
    pb.imageUrl = imageUrl;

    return pb;
  }

  factory WishlistItemModel.fromEntity(WishlistItemEntity entity) {
    final pb = WishlistItem();
    pb.id = entity.id;
    pb.productId = entity.productId;
    pb.name = entity.name;
    pb.price = entity.price;
    pb.discountPrice = entity.discountPrice ?? 0.0;
    pb.imageUrl = entity.imageUrl;

    return WishlistItemModel(
      id: entity.id,
      productId: entity.productId,
      name: entity.name,
      price: entity.price,
      discountPrice: entity.discountPrice,
      imageUrl: entity.imageUrl,
      protoWishlistItem: pb,
    );
  }
}

class WishlistModel extends WishlistEntity {
  final Wishlist? protoWishlist;

  const WishlistModel({
    required super.id,
    required super.userId,
    required super.items,
    required super.itemCount,
    this.protoWishlist,
  });

  factory WishlistModel.fromJson(Map<String, dynamic> json) {
    List<WishlistItemModel> items = [];
    if (json['items'] != null && json['items'] is List) {
      items = (json['items'] as List)
          .map((item) => WishlistItemModel.fromJson(item))
          .toList();
    }

    return WishlistModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? json['userId'] ?? '',
      items: items,
      itemCount: json['item_count'] ?? json['itemCount'] ?? 0,
      protoWishlist: null,
    );
  }

  factory WishlistModel.fromProto(Wishlist pb) {
    final items = pb.items
        .map((item) => WishlistItemModel.fromProto(item))
        .toList();

    return WishlistModel(
      id: pb.id,
      userId: pb.userId,
      items: items,
      itemCount: pb.itemCount,
      protoWishlist: pb,
    );
  }

  // Add toJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'items': items.map((item) {
        if (item is WishlistItemModel) {
          return item.toJson();
        }
        return {
          'id': item.id,
          'product_id': item.productId,
          'name': item.name,
          'price': item.price,
          'discount_price': item.discountPrice,
          'image_url': item.imageUrl,
        };
      }).toList(),
      'item_count': itemCount,
    };
  }

  Wishlist toProto() {
    if (protoWishlist != null) return protoWishlist!;

    final pb = Wishlist();
    pb.id = id;
    pb.userId = userId;
    pb.itemCount = itemCount;

    for (var item in items) {
      if (item is WishlistItemModel) {
        pb.items.add(item.toProto());
      }
    }

    return pb;
  }

  // Add factory from entity
  factory WishlistModel.fromEntity(WishlistEntity entity) {
    return WishlistModel(
      id: entity.id,
      userId: entity.userId,
      items: entity.items.map((item) {
        if (item is WishlistItemModel) return item;
        return WishlistItemModel.fromEntity(item);
      }).toList(),
      itemCount: entity.itemCount,
    );
  }
}