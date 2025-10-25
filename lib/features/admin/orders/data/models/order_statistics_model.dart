import '../../../../../generated/protos/order.pb.dart';
import '../../domain/entities/order_entity.dart';

class OrderStatisticsModel extends OrderStatisticsEntity {
  final OrderStatistics? protoOrderStatistics;

  const OrderStatisticsModel({
    super.userCount = 0,
    super.productCount = 0,
    super.orderCount = 0,
    super.revenue = 0.0,
    required super.orderStatusCounts,
    required super.recentOrders,
    required super.salesData,
    required super.categoryData,
    this.protoOrderStatistics,
  });

  factory OrderStatisticsModel.fromProto(OrderStatistics pb) {
    final orderStatusCounts = OrderStatusCountsModel.fromProto(pb.orderStatusCounts);

    final recentOrders = pb.recentOrders.map((item) =>
        RecentOrderModel.fromProto(item)).toList();

    final salesData = pb.salesData.map((item) =>
        SalesDataModel.fromProto(item)).toList();

    final categoryData = pb.categoryData.map((item) =>
        CategorySalesDataModel.fromProto(item)).toList();

    return OrderStatisticsModel(
      userCount: pb.userCount,
      productCount: pb.productCount,
      orderCount: pb.orderCount,
      revenue: pb.revenue,
      orderStatusCounts: orderStatusCounts,
      recentOrders: recentOrders,
      salesData: salesData,
      categoryData: categoryData,
      protoOrderStatistics: pb,
    );
  }

  factory OrderStatisticsModel.fromJson(Map<String, dynamic> json) {
    final orderStatusCountsJson = json['order_status_counts'] ?? {};
    final orderStatusCounts = OrderStatusCountsModel(
      pending: orderStatusCountsJson['pending'] ?? 0,
      processing: orderStatusCountsJson['processing'] ?? 0,
      shipped: orderStatusCountsJson['shipped'] ?? 0,
      delivered: orderStatusCountsJson['delivered'] ?? 0,
      cancelled: orderStatusCountsJson['cancelled'] ?? 0,
      returned: orderStatusCountsJson['returned'] ?? 0,
      refunded: orderStatusCountsJson['refunded'] ?? 0,
    );

    final List<RecentOrderEntity> recentOrders = [];
    if (json['recent_orders'] != null && json['recent_orders'] is List) {
      for (var v in json['recent_orders']) {
        recentOrders.add(RecentOrderModel.fromJson(v));
      }
    }

    final List<SalesDataEntity> salesData = [];
    if (json['sales_data'] != null && json['sales_data'] is List) {
      for (var v in json['sales_data']) {
        salesData.add(SalesDataModel.fromJson(v));
      }
    }

    final List<CategorySalesDataEntity> categoryData = [];
    if (json['category_data'] != null && json['category_data'] is List) {
      for (var v in json['category_data']) {
        categoryData.add(CategorySalesDataModel.fromJson(v));
      }
    }

    return OrderStatisticsModel(
      userCount: json['user_count'] ?? 0,
      productCount: json['product_count'] ?? 0,
      orderCount: json['order_count'] ?? 0,
      revenue: (json['revenue'] ?? 0.0).toDouble(),
      orderStatusCounts: orderStatusCounts,
      recentOrders: recentOrders,
      salesData: salesData,
      categoryData: categoryData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_count': userCount,
      'product_count': productCount,
      'order_count': orderCount,
      'revenue': revenue,
      'order_status_counts': {
        'pending': orderStatusCounts.pending,
        'processing': orderStatusCounts.processing,
        'shipped': orderStatusCounts.shipped,
        'delivered': orderStatusCounts.delivered,
        'cancelled': orderStatusCounts.cancelled,
        'returned': orderStatusCounts.returned,
        'refunded': orderStatusCounts.refunded,
      },
      'recent_orders': recentOrders.map((order) =>
          (order as RecentOrderModel).toJson()).toList(),
      'sales_data': salesData.map((data) =>
          (data as SalesDataModel).toJson()).toList(),
      'category_data': categoryData.map((data) =>
          (data as CategorySalesDataModel).toJson()).toList(),
    };
  }

  OrderStatistics toProto() {
    if (protoOrderStatistics != null) return protoOrderStatistics!;

    final pb = OrderStatistics();
    pb.userCount = userCount;
    pb.productCount = productCount;
    pb.orderCount = orderCount;
    pb.revenue = revenue;
    pb.orderStatusCounts = (orderStatusCounts as OrderStatusCountsModel).toProto();

    for (var order in recentOrders) {
      pb.recentOrders.add((order as RecentOrderModel).toProto());
    }

    for (var data in salesData) {
      pb.salesData.add((data as SalesDataModel).toProto());
    }

    for (var data in categoryData) {
      pb.categoryData.add((data as CategorySalesDataModel).toProto());
    }

    return pb;
  }
}

class OrderStatusCountsModel extends OrderStatusCountsEntity {
  final OrderStatusCounts? protoStatusCounts;

  const OrderStatusCountsModel({
    super.pending = 0,
    super.processing = 0,
    super.shipped = 0,
    super.delivered = 0,
    super.cancelled = 0,
    super.returned = 0,
    super.refunded = 0,
    this.protoStatusCounts,
  });

  factory OrderStatusCountsModel.fromProto(OrderStatusCounts pb) {
    return OrderStatusCountsModel(
      pending: pb.pending,
      processing: pb.processing,
      shipped: pb.shipped,
      delivered: pb.delivered,
      cancelled: pb.cancelled,
      returned: pb.returned,
      refunded: pb.refunded,
      protoStatusCounts: pb,
    );
  }

  factory OrderStatusCountsModel.fromJson(Map<String, dynamic> json) {
    return OrderStatusCountsModel(
      pending: json['pending'] ?? 0,
      processing: json['processing'] ?? 0,
      shipped: json['shipped'] ?? 0,
      delivered: json['delivered'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
      returned: json['returned'] ?? 0,
      refunded: json['refunded'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pending': pending,
      'processing': processing,
      'shipped': shipped,
      'delivered': delivered,
      'cancelled': cancelled,
      'returned': returned,
      'refunded': refunded,
    };
  }

  OrderStatusCounts toProto() {
    if (protoStatusCounts != null) return protoStatusCounts!;

    final pb = OrderStatusCounts();
    pb.pending = pending;
    pb.processing = processing;
    pb.shipped = shipped;
    pb.delivered = delivered;
    pb.cancelled = cancelled;
    pb.returned = returned;
    pb.refunded = refunded;

    return pb;
  }
}

class RecentOrderModel extends RecentOrderEntity {
  final RecentOrder? protoRecentOrder;

  const RecentOrderModel({
    required super.id,
    required super.userId,
    required super.totalAmount,
    required super.paymentMethod,
    required super.paymentStatus,
    required super.orderStatus,
    super.transactionId = '',
    required super.createdAt,
    required super.userName,
    required super.itemCount,
    this.protoRecentOrder,
  });

  factory RecentOrderModel.fromProto(RecentOrder pb) {
    return RecentOrderModel(
      id: pb.id,
      userId: pb.userId,
      totalAmount: pb.totalAmount,
      paymentMethod: pb.paymentMethod,
      paymentStatus: pb.paymentStatus,
      orderStatus: pb.orderStatus,
      transactionId: pb.transactionId,
      createdAt: pb.createdAt,
      userName: pb.userName,
      itemCount: pb.itemCount,
      protoRecentOrder: pb,
    );
  }

  factory RecentOrderModel.fromJson(Map<String, dynamic> json) {
    return RecentOrderModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      totalAmount: (json['total_amount'] ?? 0.0).toDouble(),
      paymentMethod: json['payment_method'] ?? '',
      paymentStatus: json['payment_status'] ?? '',
      orderStatus: json['order_status'] ?? '',
      transactionId: json['transaction_id'] ?? '',
      createdAt: json['created_at'] ?? '',
      userName: json['user_name'] ?? '',
      itemCount: json['item_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'order_status': orderStatus,
      'transaction_id': transactionId,
      'created_at': createdAt,
      'user_name': userName,
      'item_count': itemCount,
    };
  }

  RecentOrder toProto() {
    if (protoRecentOrder != null) return protoRecentOrder!;

    final pb = RecentOrder();
    pb.id = id;
    pb.userId = userId;
    pb.totalAmount = totalAmount;
    pb.paymentMethod = paymentMethod;
    pb.paymentStatus = paymentStatus;
    pb.orderStatus = orderStatus;
    pb.transactionId = transactionId;
    pb.createdAt = createdAt;
    pb.userName = userName;
    pb.itemCount = itemCount;

    return pb;
  }
}

class SalesDataModel extends SalesDataEntity {
  final SalesData? protoSalesData;

  const SalesDataModel({
    required super.date,
    required super.sales,
    this.protoSalesData,
  });

  factory SalesDataModel.fromProto(SalesData pb) {
    return SalesDataModel(
      date: pb.date,
      sales: pb.sales,
      protoSalesData: pb,
    );
  }

  factory SalesDataModel.fromJson(Map<String, dynamic> json) {
    return SalesDataModel(
      date: json['date'] ?? '',
      sales: (json['sales'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'sales': sales,
    };
  }

  SalesData toProto() {
    if (protoSalesData != null) return protoSalesData!;

    final pb = SalesData();
    pb.date = date;
    pb.sales = sales;

    return pb;
  }
}

class CategorySalesDataModel extends CategorySalesDataEntity {
  final CategorySalesData? protoCategorySalesData;

  const CategorySalesDataModel({
    required super.category,
    required super.sales,
    required super.percentage,
    this.protoCategorySalesData,
  });

  factory CategorySalesDataModel.fromProto(CategorySalesData pb) {
    return CategorySalesDataModel(
      category: pb.category,
      sales: pb.sales,
      percentage: pb.percentage,
      protoCategorySalesData: pb,
    );
  }

  factory CategorySalesDataModel.fromJson(Map<String, dynamic> json) {
    return CategorySalesDataModel(
      category: json['category'] ?? '',
      sales: (json['sales'] ?? 0.0).toDouble(),
      percentage: json['percentage'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'sales': sales,
      'percentage': percentage,
    };
  }

  CategorySalesData toProto() {
    if (protoCategorySalesData != null) return protoCategorySalesData!;

    final pb = CategorySalesData();
    pb.category = category;
    pb.sales = sales;
    pb.percentage = percentage;

    return pb;
  }
}