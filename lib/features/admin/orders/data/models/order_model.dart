import '../../../../../generated/protos/order.pb.dart';
import '../../domain/entities/order_entity.dart';
import '../../../users/domain/entities/address_entity.dart';
import '../../../users/data/models/address_model.dart';

class OrderModel extends OrderEntity {
  final Order? protoOrder;

  const OrderModel({
    required super.id,
    required super.userId,
    required super.totalAmount,
    required super.paymentMethod,
    required super.paymentStatus,
    required super.orderStatus,
    super.transactionId = '',
    required super.shippingAddressId,
    required super.createdAt,
    required super.updatedAt,
    required super.items,
    super.shippingAddress,
    super.displayOrderNumber,
    this.protoOrder,
  });

  factory OrderModel.fromProto(Order pb) {
    final items = pb.items.map((item) => OrderItemModel.fromProto(item)).toList();

    AddressEntity? shippingAddress;
    if (pb.hasShippingAddress()) {
      shippingAddress = AddressModel.fromProto(pb.shippingAddress);
    }

    return OrderModel(
      id: pb.id,
      userId: pb.userId,
      totalAmount: pb.totalAmount,
      paymentMethod: pb.paymentMethod,
      paymentStatus: pb.paymentStatus,
      orderStatus: pb.orderStatus,
      transactionId: pb.transactionId,
      shippingAddressId: pb.shippingAddressId,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      items: items,
      shippingAddress: shippingAddress,
      displayOrderNumber: pb.hasDisplayOrderNumber() ? pb.displayOrderNumber : null,
      protoOrder: pb,
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    

    // FIXED: Parse items with detailed logging
    List<OrderItemEntity> items = [];
    if (json['items'] != null) {
      
      if (json['items'] is List) {
        items = (json['items'] as List)
            .map((item) {
          
          return OrderItemModel.fromJson(item as Map<String, dynamic>);
        })
            .toList();
        
      }
    } else {
      
    }

    AddressEntity? shippingAddress;
    if (json['shipping_address'] != null) {
      shippingAddress = AddressModel.fromJson(json['shipping_address']);
    }

    return OrderModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      totalAmount: (json['total_amount'] ?? 0.0).toDouble(),
      paymentMethod: json['payment_method'] ?? '',
      paymentStatus: json['payment_status'] ?? '',
      orderStatus: json['order_status'] ?? '',
      transactionId: json['transaction_id'] ?? '',
      shippingAddressId: json['shipping_address_id']?.toString() ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      items: items,
      shippingAddress: shippingAddress,
      displayOrderNumber: json['display_order_number']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'id': id,
      'user_id': userId,
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'order_status': orderStatus,
      'transaction_id': transactionId,
      'shipping_address_id': shippingAddressId,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'items': items.map((item) => (item as OrderItemModel).toJson()).toList(),
    };

    if (displayOrderNumber != null) {
      data['display_order_number'] = displayOrderNumber;
    }

    if (shippingAddress != null) {
      data['shipping_address'] = (shippingAddress as AddressModel).toJson();
    }

    return data;
  }

  Order toProto() {
    if (protoOrder != null) return protoOrder!;

    final pb = Order();
    pb.id = id;
    pb.userId = userId;
    pb.totalAmount = totalAmount;
    pb.paymentMethod = paymentMethod;
    pb.paymentStatus = paymentStatus;
    pb.orderStatus = orderStatus;
    pb.transactionId = transactionId;
    pb.shippingAddressId = shippingAddressId;
    pb.createdAt = createdAt;
    pb.updatedAt = updatedAt;

    if (displayOrderNumber != null) {
      pb.displayOrderNumber = displayOrderNumber!;
    }

    for (var item in items) {
      final itemModel = item as OrderItemModel;
      pb.items.add(itemModel.toProto());
    }

    if (shippingAddress != null) {
      final addressModel = shippingAddress as AddressModel;
      pb.shippingAddress = addressModel.toProto();
    }

    return pb;
  }

  factory OrderModel.fromEntity(OrderEntity entity) {
    return OrderModel(
      id: entity.id,
      userId: entity.userId,
      totalAmount: entity.totalAmount,
      paymentMethod: entity.paymentMethod,
      paymentStatus: entity.paymentStatus,
      orderStatus: entity.orderStatus,
      transactionId: entity.transactionId,
      shippingAddressId: entity.shippingAddressId,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      items: entity.items.map((item) => OrderItemModel.fromEntity(item)).toList(),
      shippingAddress: entity.shippingAddress,
      displayOrderNumber: entity.displayOrderNumber,
    );
  }
}

class OrderItemModel extends OrderItemEntity {
  final OrderItem? protoOrderItem;

  const OrderItemModel({
    required super.id,
    required super.orderId,
    required super.productId,
    super.variantId = '',
    required super.productName,
    required super.unitPrice,
    required super.quantity,
    required super.totalPrice,
    super.imageUrl = '',
    super.size = '',
    super.color = '',
    this.protoOrderItem,
  });

  factory OrderItemModel.fromProto(OrderItem pb) {
    return OrderItemModel(
      id: pb.id,
      orderId: pb.orderId,
      productId: pb.productId,
      variantId: pb.variantId,
      productName: pb.productName,
      unitPrice: pb.unitPrice,
      quantity: pb.quantity,
      totalPrice: pb.totalPrice,
      imageUrl: pb.imageUrl,
      size: pb.size,
      color: pb.color,
      protoOrderItem: pb,
    );
  }

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    

    return OrderItemModel(
      id: json['id']?.toString() ?? '',
      orderId: json['order_id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      variantId: json['variant_id']?.toString() ?? '',
      productName: json['product_name']?.toString() ?? json['name']?.toString() ?? 'Unknown Product',
      unitPrice: _parseDouble(json['unit_price'] ?? json['price'] ?? 0.0),
      quantity: _parseInt(json['quantity'] ?? 1),
      totalPrice: _parseDouble(json['total_price'] ?? json['total'] ?? 0.0),
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString() ?? '',
      size: json['size']?.toString() ?? '',
      color: json['color']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'variant_id': variantId,
      'product_name': productName,
      'unit_price': unitPrice,
      'quantity': quantity,
      'total_price': totalPrice,
      'image_url': imageUrl,
      'size': size,
      'color': color,
    };
  }

  OrderItem toProto() {
    if (protoOrderItem != null) return protoOrderItem!;

    final pb = OrderItem();
    pb.id = id;
    pb.orderId = orderId;
    pb.productId = productId;
    pb.variantId = variantId;
    pb.productName = productName;
    pb.unitPrice = unitPrice;
    pb.quantity = quantity;
    pb.totalPrice = totalPrice;
    pb.imageUrl = imageUrl;
    pb.size = size;
    pb.color = color;

    return pb;
  }

  factory OrderItemModel.fromEntity(OrderItemEntity entity) {
    return OrderItemModel(
      id: entity.id,
      orderId: entity.orderId,
      productId: entity.productId,
      variantId: entity.variantId,
      productName: entity.productName,
      unitPrice: entity.unitPrice,
      quantity: entity.quantity,
      totalPrice: entity.totalPrice,
      imageUrl: entity.imageUrl,
      size: entity.size,
      color: entity.color,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}