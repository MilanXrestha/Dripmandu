import '../../domain/entities/dashboard_entity.dart';

class DashboardModel extends DashboardEntity {
  const DashboardModel({
    required super.userCount,
    required super.productCount,
    required super.orderCount,
    required super.revenue,
    required super.categoryCount,
    required super.bannerCount,
    required super.shortsCount,
    required super.reviewCount,
    required super.topRatedProductCount,
    required super.featuredProductCount,
    required super.lowStockProductCount,
    required super.newArrivalCount,
    required super.orderStatusCounts,
    required super.recentOrders,
    required super.salesData,
    required super.categoryData,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final orderStatusCountsJson = json['orderStatusCounts'] ?? {};
    final recentOrdersJson = json['recentOrders'] ?? [];
    final salesDataJson = json['salesData'] ?? [];
    final categoryDataJson = json['categoryData'] ?? [];

    final orderStatusCounts = OrderStatusCounts(
      pending: orderStatusCountsJson['pending'] ?? 0,
      processing: orderStatusCountsJson['processing'] ?? 0,
      shipped: orderStatusCountsJson['shipped'] ?? 0,
      delivered: orderStatusCountsJson['delivered'] ?? 0,
      cancelled: orderStatusCountsJson['cancelled'] ?? 0,
      returned: orderStatusCountsJson['returned'] ?? 0,
      refunded: orderStatusCountsJson['refunded'] ?? 0,
    );

    final recentOrders = recentOrdersJson is List
        ? recentOrdersJson
        .map<RecentOrder>(
          (item) => RecentOrder(
        id: item['id']?.toString() ?? '',
        userId: item['user_id']?.toString() ?? '',
        totalAmount: (item['total_amount'] ?? 0).toDouble(),
        paymentMethod: item['payment_method']?.toString() ?? '',
        paymentStatus: item['payment_status']?.toString() ?? '',
        orderStatus: item['order_status']?.toString() ?? '',
        transactionId: item['transaction_id']?.toString(),
        createdAt: item['created_at']?.toString() ?? '',
        userName: item['user_name']?.toString() ?? '',
        itemCount: item['item_count'] ?? 0,
      ),
    )
        .toList()
        : <RecentOrder>[];

    final salesData = salesDataJson is List
        ? salesDataJson
        .map<SalesData>(
          (item) => SalesData(
        date: item['date']?.toString() ?? '',
        sales: (item['sales'] ?? 0).toDouble(),
      ),
    )
        .toList()
        : <SalesData>[];

    final categoryData = categoryDataJson is List
        ? categoryDataJson
        .map<CategorySalesData>(
          (item) => CategorySalesData(
        category: item['category']?.toString() ?? '',
        sales: (item['sales'] ?? 0).toDouble(),
        percentage: item['percentage'] ?? 0,
      ),
    )
        .toList()
        : <CategorySalesData>[];

    return DashboardModel(
      userCount: json['userCount'] ?? 0,
      productCount: json['productCount'] ?? 0,
      orderCount: json['orderCount'] ?? 0,
      revenue: (json['revenue'] ?? 0).toDouble(),
      categoryCount: json['categoryCount'] ?? 0,
      bannerCount: json['bannerCount'] ?? 0,
      shortsCount: json['shortsCount'] ?? 0,
      reviewCount: json['reviewCount'] ?? 0,
      topRatedProductCount: json['topRatedProductCount'] ?? 0,
      featuredProductCount: json['featuredProductCount'] ?? 0,
      lowStockProductCount: json['lowStockProductCount'] ?? 0,
      newArrivalCount: json['newArrivalCount'] ?? 0,
      orderStatusCounts: orderStatusCounts,
      recentOrders: recentOrders,
      salesData: salesData,
      categoryData: categoryData,
    );
  }

  Map<String, dynamic> toJson() {
    final orderStatusCountsMap = {
      'pending': orderStatusCounts.pending,
      'processing': orderStatusCounts.processing,
      'shipped': orderStatusCounts.shipped,
      'delivered': orderStatusCounts.delivered,
      'cancelled': orderStatusCounts.cancelled,
      'returned': orderStatusCounts.returned,
      'refunded': orderStatusCounts.refunded,
    };

    final recentOrdersList = recentOrders
        .map(
          (order) => {
            'id': order.id,
            'user_id': order.userId,
            'total_amount': order.totalAmount,
            'payment_method': order.paymentMethod,
            'payment_status': order.paymentStatus,
            'order_status': order.orderStatus,
            'transaction_id': order.transactionId,
            'created_at': order.createdAt,
            'user_name': order.userName,
            'item_count': order.itemCount,
          },
        )
        .toList();

    final salesDataList = salesData
        .map((data) => {'date': data.date, 'sales': data.sales})
        .toList();

    final categoryDataList = categoryData
        .map(
          (data) => {
            'category': data.category,
            'sales': data.sales,
            'percentage': data.percentage,
          },
        )
        .toList();

    return {
      'userCount': userCount,
      'productCount': productCount,
      'orderCount': orderCount,
      'revenue': revenue,
      'categoryCount': categoryCount,
      'bannerCount': bannerCount,
      'shortsCount': shortsCount,
      'reviewCount': reviewCount,
      'topRatedProductCount': topRatedProductCount,
      'featuredProductCount': featuredProductCount,
      'lowStockProductCount': lowStockProductCount,
      'newArrivalCount': newArrivalCount,
      'orderStatusCounts': orderStatusCountsMap,
      'recentOrders': recentOrdersList,
      'salesData': salesDataList,
      'categoryData': categoryDataList,
    };
  }
}
