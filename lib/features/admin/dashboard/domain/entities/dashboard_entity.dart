import 'package:equatable/equatable.dart';

class DashboardEntity extends Equatable {
  final int userCount;
  final int productCount;
  final int orderCount;
  final double revenue;
  final int categoryCount;
  final int bannerCount;
  final int shortsCount;
  final int reviewCount;
  final int topRatedProductCount;
  final int featuredProductCount;
  final int lowStockProductCount;
  final int newArrivalCount;
  final OrderStatusCounts orderStatusCounts;
  final List<RecentOrder> recentOrders;
  final List<SalesData> salesData;
  final List<CategorySalesData> categoryData;

  const DashboardEntity({
    required this.userCount,
    required this.productCount,
    required this.orderCount,
    required this.revenue,
    required this.categoryCount,
    required this.bannerCount,
    required this.shortsCount,
    required this.reviewCount,
    required this.topRatedProductCount,
    required this.featuredProductCount,
    required this.lowStockProductCount,
    required this.newArrivalCount,
    required this.orderStatusCounts,
    required this.recentOrders,
    required this.salesData,
    required this.categoryData,
  });

  static DashboardEntity empty() {
    return DashboardEntity(
      userCount: 0,
      productCount: 0,
      orderCount: 0,
      revenue: 0.0,
      categoryCount: 0,
      bannerCount: 0,
      shortsCount: 0,
      reviewCount: 0,
      topRatedProductCount: 0,
      featuredProductCount: 0,
      lowStockProductCount: 0,
      newArrivalCount: 0,
      orderStatusCounts: OrderStatusCounts(
        pending: 0,
        processing: 0,
        shipped: 0,
        delivered: 0,
        cancelled: 0,
        returned: 0,
        refunded: 0,
      ),
      recentOrders: [],
      salesData: [],
      categoryData: [],
    );
  }

  @override
  List<Object?> get props => [
    userCount,
    productCount,
    orderCount,
    revenue,
    categoryCount,
    bannerCount,
    shortsCount,
    reviewCount,
    topRatedProductCount,
    featuredProductCount,
    lowStockProductCount,
    newArrivalCount,
    orderStatusCounts,
    recentOrders,
    salesData,
    categoryData,
  ];
}

class OrderStatusCounts extends Equatable {
  final int pending;
  final int processing;
  final int shipped;
  final int delivered;
  final int cancelled;
  final int returned;
  final int refunded;

  const OrderStatusCounts({
    this.pending = 0,
    this.processing = 0,
    this.shipped = 0,
    this.delivered = 0,
    this.cancelled = 0,
    this.returned = 0,
    this.refunded = 0,
  });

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

class RecentOrder extends Equatable {
  final String id;
  final String userId;
  final double totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String orderStatus;
  final String? transactionId;
  final String createdAt;
  final String userName;
  final int itemCount;

  const RecentOrder({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.orderStatus,
    this.transactionId,
    required this.createdAt,
    required this.userName,
    required this.itemCount,
  });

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

class SalesData extends Equatable {
  final String date;
  final double sales;

  const SalesData({required this.date, required this.sales});

  @override
  List<Object?> get props => [date, sales];
}

class CategorySalesData extends Equatable {
  final String category;
  final double sales;
  final int percentage;

  const CategorySalesData({
    required this.category,
    required this.sales,
    required this.percentage,
  });

  @override
  List<Object?> get props => [category, sales, percentage];
}
