import 'package:equatable/equatable.dart';
import '../../../users/domain/entities/address_entity.dart';

class OrderEntity extends Equatable {
  final String id;
  final String userId;
  final double totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus;
  final String transactionId;
  final String shippingAddressId;
  final String createdAt;
  final String updatedAt;
  final List<OrderItemEntity> items;
  final AddressEntity? shippingAddress;
  final String? displayOrderNumber; // NEW

  const OrderEntity({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    this.transactionId = '',
    required this.shippingAddressId,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
    this.shippingAddress,
    this.displayOrderNumber, // NEW
  });

  // NEW - Get formatted order number
  String get formattedOrderNumber {
    final cleanNumber = (displayOrderNumber ?? id).replaceAll('#', '');
    return '#$cleanNumber';
  }


  factory OrderEntity.empty() => OrderEntity(
    id: '',
    userId: '',
    totalAmount: 0.0,
    paymentMethod: '',
    paymentStatus: '',
    orderStatus: '',
    shippingAddressId: '',
    createdAt: '',
    updatedAt: '',
    items: const [],
  );

  OrderEntity copyWith({
    String? id,
    String? userId,
    double? totalAmount,
    String? paymentMethod,
    String? paymentStatus,
    String? orderStatus,
    String? transactionId,
    String? shippingAddressId,
    String? createdAt,
    String? updatedAt,
    List<OrderItemEntity>? items,
    AddressEntity? shippingAddress,
    String? displayOrderNumber, // NEW
  }) {
    return OrderEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      orderStatus: orderStatus ?? this.orderStatus,
      transactionId: transactionId ?? this.transactionId,
      shippingAddressId: shippingAddressId ?? this.shippingAddressId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      displayOrderNumber: displayOrderNumber ?? this.displayOrderNumber, // NEW
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    totalAmount,
    paymentMethod,
    paymentStatus,
    orderStatus,
    transactionId,
    shippingAddressId,
    createdAt,
    updatedAt,
    items,
    shippingAddress,
    displayOrderNumber, // NEW
  ];
}

class OrderItemEntity extends Equatable {
  final String id;
  final String orderId;
  final String productId;
  final String variantId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final double totalPrice;
  final String imageUrl;
  final String size;
  final String color;

  const OrderItemEntity({
    required this.id,
    required this.orderId,
    required this.productId,
    this.variantId = '',
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.totalPrice,
    this.imageUrl = '',
    this.size = '',
    this.color = '',
  });

  factory OrderItemEntity.empty() => const OrderItemEntity(
    id: '',
    orderId: '',
    productId: '',
    productName: '',
    unitPrice: 0.0,
    quantity: 0,
    totalPrice: 0.0,
  );

  OrderItemEntity copyWith({
    String? id,
    String? orderId,
    String? productId,
    String? variantId,
    String? productName,
    double? unitPrice,
    int? quantity,
    double? totalPrice,
    String? imageUrl,
    String? size,
    String? color,
  }) {
    return OrderItemEntity(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      productName: productName ?? this.productName,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      totalPrice: totalPrice ?? this.totalPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      size: size ?? this.size,
      color: color ?? this.color,
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderId,
    productId,
    variantId,
    productName,
    unitPrice,
    quantity,
    totalPrice,
    imageUrl,
    size,
    color,
  ];
}

// ... Rest of the entities (OrderStatusCountsEntity, RecentOrderEntity, etc.) remain the same
class OrderStatusCountsEntity extends Equatable {
  final int pending;
  final int processing;
  final int shipped;
  final int delivered;
  final int cancelled;
  final int returned;
  final int refunded;

  const OrderStatusCountsEntity({
    this.pending = 0,
    this.processing = 0,
    this.shipped = 0,
    this.delivered = 0,
    this.cancelled = 0,
    this.returned = 0,
    this.refunded = 0,
  });

  int get total => pending + processing + shipped + delivered + cancelled + returned + refunded;

  factory OrderStatusCountsEntity.empty() => const OrderStatusCountsEntity();

  OrderStatusCountsEntity copyWith({
    int? pending,
    int? processing,
    int? shipped,
    int? delivered,
    int? cancelled,
    int? returned,
    int? refunded,
  }) {
    return OrderStatusCountsEntity(
      pending: pending ?? this.pending,
      processing: processing ?? this.processing,
      shipped: shipped ?? this.shipped,
      delivered: delivered ?? this.delivered,
      cancelled: cancelled ?? this.cancelled,
      returned: returned ?? this.returned,
      refunded: refunded ?? this.refunded,
    );
  }

  @override
  List<Object?> get props => [
    pending,
    processing,
    shipped,
    delivered,
    cancelled,
    returned,
    refunded,
  ];
}

class RecentOrderEntity extends Equatable {
  final String id;
  final String userId;
  final double totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus;
  final String transactionId;
  final String createdAt;
  final String userName;
  final int itemCount;

  const RecentOrderEntity({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    this.transactionId = '',
    required this.createdAt,
    required this.userName,
    required this.itemCount,
  });

  factory RecentOrderEntity.empty() => const RecentOrderEntity(
    id: '',
    userId: '',
    totalAmount: 0.0,
    paymentMethod: '',
    paymentStatus: '',
    orderStatus: '',
    createdAt: '',
    userName: '',
    itemCount: 0,
  );

  RecentOrderEntity copyWith({
    String? id,
    String? userId,
    double? totalAmount,
    String? paymentMethod,
    String? paymentStatus,
    String? orderStatus,
    String? transactionId,
    String? createdAt,
    String? userName,
    int? itemCount,
  }) {
    return RecentOrderEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      orderStatus: orderStatus ?? this.orderStatus,
      transactionId: transactionId ?? this.transactionId,
      createdAt: createdAt ?? this.createdAt,
      userName: userName ?? this.userName,
      itemCount: itemCount ?? this.itemCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    totalAmount,
    paymentMethod,
    paymentStatus,
    orderStatus,
    transactionId,
    createdAt,
    userName,
    itemCount,
  ];
}

class OrderStatisticsEntity extends Equatable {
  final int userCount;
  final int productCount;
  final int orderCount;
  final double revenue;
  final OrderStatusCountsEntity orderStatusCounts;
  final List<RecentOrderEntity> recentOrders;
  final List<SalesDataEntity> salesData;
  final List<CategorySalesDataEntity> categoryData;

  const OrderStatisticsEntity({
    this.userCount = 0,
    this.productCount = 0,
    this.orderCount = 0,
    this.revenue = 0.0,
    required this.orderStatusCounts,
    required this.recentOrders,
    required this.salesData,
    required this.categoryData,
  });

  factory OrderStatisticsEntity.empty() => OrderStatisticsEntity(
    orderStatusCounts: OrderStatusCountsEntity.empty(),
    recentOrders: const [],
    salesData: const [],
    categoryData: const [],
  );

  OrderStatisticsEntity copyWith({
    int? userCount,
    int? productCount,
    int? orderCount,
    double? revenue,
    OrderStatusCountsEntity? orderStatusCounts,
    List<RecentOrderEntity>? recentOrders,
    List<SalesDataEntity>? salesData,
    List<CategorySalesDataEntity>? categoryData,
  }) {
    return OrderStatisticsEntity(
      userCount: userCount ?? this.userCount,
      productCount: productCount ?? this.productCount,
      orderCount: orderCount ?? this.orderCount,
      revenue: revenue ?? this.revenue,
      orderStatusCounts: orderStatusCounts ?? this.orderStatusCounts,
      recentOrders: recentOrders ?? this.recentOrders,
      salesData: salesData ?? this.salesData,
      categoryData: categoryData ?? this.categoryData,
    );
  }

  @override
  List<Object?> get props => [
    userCount,
    productCount,
    orderCount,
    revenue,
    orderStatusCounts,
    recentOrders,
    salesData,
    categoryData,
  ];
}

class SalesDataEntity extends Equatable {
  final String date;
  final double sales;

  const SalesDataEntity({
    required this.date,
    required this.sales,
  });

  factory SalesDataEntity.empty() => const SalesDataEntity(
    date: '',
    sales: 0.0,
  );

  SalesDataEntity copyWith({
    String? date,
    double? sales,
  }) {
    return SalesDataEntity(
      date: date ?? this.date,
      sales: sales ?? this.sales,
    );
  }

  @override
  List<Object?> get props => [date, sales];
}

class CategorySalesDataEntity extends Equatable {
  final String category;
  final double sales;
  final int percentage;

  const CategorySalesDataEntity({
    required this.category,
    required this.sales,
    required this.percentage,
  });

  factory CategorySalesDataEntity.empty() => const CategorySalesDataEntity(
    category: '',
    sales: 0.0,
    percentage: 0,
  );

  CategorySalesDataEntity copyWith({
    String? category,
    double? sales,
    int? percentage,
  }) {
    return CategorySalesDataEntity(
      category: category ?? this.category,
      sales: sales ?? this.sales,
      percentage: percentage ?? this.percentage,
    );
  }

  @override
  List<Object?> get props => [category, sales, percentage];
}