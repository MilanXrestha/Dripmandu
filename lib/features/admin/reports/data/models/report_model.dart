import '../../../../../../../generated/protos/report.pb.dart' as proto;
import '../../domain/entities/report_entity.dart';

class ReportModel extends ReportEntity {
  final proto.Report? protoReport;

  const ReportModel({
    required super.categoryAnalytics,
    required super.paymentMethodAnalytics,
    required super.orderStatusAnalytics,
    required super.monthlyRevenue,
    required super.dailyRevenue,
    required super.growthRates,
    this.protoReport,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    // Parse category analytics
    final categoryAnalyticsList = (json['category_analytics'] as List? ?? [])
        .map((item) => CategoryAnalyticsModel.fromJson(item))
        .toList();

    // Parse payment method analytics
    final paymentMethodAnalyticsList = (json['payment_method_analytics'] as List? ?? [])
        .map((item) => PaymentMethodAnalyticsModel.fromJson(item))
        .toList();

    // Parse order status analytics
    final orderStatusAnalyticsList = (json['order_status_analytics'] as List? ?? [])
        .map((item) => OrderStatusAnalyticsModel.fromJson(item))
        .toList();

    // Parse monthly revenue
    final monthlyRevenueList = (json['monthly_revenue'] as List? ?? [])
        .map((item) => MonthlyRevenueDataModel.fromJson(item))
        .toList();

    // Parse daily revenue
    final dailyRevenueList = (json['daily_revenue'] as List? ?? [])
        .map((item) => DailyRevenueDataModel.fromJson(item))
        .toList();

    // Parse growth rates
    final growthRatesMap = <String, double>{};
    if (json['growth_rates'] != null && json['growth_rates'] is Map) {
      json['growth_rates'].forEach((key, value) {
        growthRatesMap[key.toString()] = (value is num) ? value.toDouble() : 0.0;
      });
    }

    return ReportModel(
      categoryAnalytics: categoryAnalyticsList,
      paymentMethodAnalytics: paymentMethodAnalyticsList,
      orderStatusAnalytics: orderStatusAnalyticsList,
      monthlyRevenue: monthlyRevenueList,
      dailyRevenue: dailyRevenueList,
      growthRates: growthRatesMap,
    );
  }

  factory ReportModel.fromProto(proto.Report pb) {
    // Convert category analytics
    final categoryAnalytics = pb.categoryAnalytics
        .map((item) => CategoryAnalyticsModel.fromProto(item))
        .toList();

    // Convert payment method analytics
    final paymentMethodAnalytics = pb.paymentMethodAnalytics
        .map((item) => PaymentMethodAnalyticsModel.fromProto(item))
        .toList();

    // Convert order status analytics
    final orderStatusAnalytics = pb.orderStatusAnalytics
        .map((item) => OrderStatusAnalyticsModel.fromProto(item))
        .toList();

    // Convert monthly revenue
    final monthlyRevenue = pb.monthlyRevenue
        .map((item) => MonthlyRevenueDataModel.fromProto(item))
        .toList();

    // Convert daily revenue
    final dailyRevenue = pb.dailyRevenue
        .map((item) => DailyRevenueDataModel.fromProto(item))
        .toList();

    // Convert growth rates
    final growthRates = <String, double>{};
    pb.growthRates.forEach((key, value) {
      growthRates[key] = value;
    });

    return ReportModel(
      categoryAnalytics: categoryAnalytics,
      paymentMethodAnalytics: paymentMethodAnalytics,
      orderStatusAnalytics: orderStatusAnalytics,
      monthlyRevenue: monthlyRevenue,
      dailyRevenue: dailyRevenue,
      growthRates: growthRates,
      protoReport: pb,
    );
  }

  // Convert from entity to model
  factory ReportModel.fromEntity(ReportEntity entity) {
    // Convert all sub-entities
    final categoryAnalytics = entity.categoryAnalytics
        .map((item) => CategoryAnalyticsModel(
        category: item.category,
        salesAmount: item.salesAmount,
        orderCount: item.orderCount,
        percentage: item.percentage))
        .toList();

    final paymentMethodAnalytics = entity.paymentMethodAnalytics
        .map((item) => PaymentMethodAnalyticsModel(
        method: item.method,
        amount: item.amount,
        count: item.count,
        percentage: item.percentage))
        .toList();

    final orderStatusAnalytics = entity.orderStatusAnalytics
        .map((item) => OrderStatusAnalyticsModel(
        status: item.status,
        count: item.count,
        percentage: item.percentage))
        .toList();

    final monthlyRevenue = entity.monthlyRevenue
        .map((item) => MonthlyRevenueDataModel(
        month: item.month,
        year: item.year,
        revenue: item.revenue,
        orderCount: item.orderCount))
        .toList();

    final dailyRevenue = entity.dailyRevenue
        .map((item) => DailyRevenueDataModel(
        date: item.date,
        revenue: item.revenue,
        orderCount: item.orderCount))
        .toList();

    return ReportModel(
      categoryAnalytics: categoryAnalytics,
      paymentMethodAnalytics: paymentMethodAnalytics,
      orderStatusAnalytics: orderStatusAnalytics,
      monthlyRevenue: monthlyRevenue,
      dailyRevenue: dailyRevenue,
      growthRates: entity.growthRates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_analytics': categoryAnalytics
          .map((item) => (item as CategoryAnalyticsModel).toJson())
          .toList(),
      'payment_method_analytics': paymentMethodAnalytics
          .map((item) => (item as PaymentMethodAnalyticsModel).toJson())
          .toList(),
      'order_status_analytics': orderStatusAnalytics
          .map((item) => (item as OrderStatusAnalyticsModel).toJson())
          .toList(),
      'monthly_revenue': monthlyRevenue
          .map((item) => (item as MonthlyRevenueDataModel).toJson())
          .toList(),
      'daily_revenue': dailyRevenue
          .map((item) => (item as DailyRevenueDataModel).toJson())
          .toList(),
      'growth_rates': growthRates,
    };
  }

  proto.Report toProto() {
    if (protoReport != null) return protoReport!;

    final pb = proto.Report();

    // Add category analytics
    pb.categoryAnalytics.addAll(
        categoryAnalytics.map((item) => (item as CategoryAnalyticsModel).toProto())
    );

    // Add payment method analytics
    pb.paymentMethodAnalytics.addAll(
        paymentMethodAnalytics.map((item) => (item as PaymentMethodAnalyticsModel).toProto())
    );

    // Add order status analytics
    pb.orderStatusAnalytics.addAll(
        orderStatusAnalytics.map((item) => (item as OrderStatusAnalyticsModel).toProto())
    );

    // Add monthly revenue
    pb.monthlyRevenue.addAll(
        monthlyRevenue.map((item) => (item as MonthlyRevenueDataModel).toProto())
    );

    // Add daily revenue
    pb.dailyRevenue.addAll(
        dailyRevenue.map((item) => (item as DailyRevenueDataModel).toProto())
    );

    // Add growth rates
    growthRates.forEach((key, value) {
      pb.growthRates[key] = value;
    });

    return pb;
  }
}

class CategoryAnalyticsModel extends CategoryAnalytics {
  const CategoryAnalyticsModel({
    required super.category,
    required super.salesAmount,
    required super.orderCount,
    required super.percentage,
  });

  factory CategoryAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return CategoryAnalyticsModel(
      category: json['category'] ?? '',
      salesAmount: (json['sales_amount'] is num) ? json['sales_amount'].toDouble() : 0.0,
      orderCount: json['order_count'] ?? 0,
      percentage: (json['percentage'] is num) ? json['percentage'].toDouble() : 0.0,
    );
  }

  factory CategoryAnalyticsModel.fromProto(proto.CategoryAnalytics pb) {
    return CategoryAnalyticsModel(
      category: pb.category,
      salesAmount: pb.salesAmount,
      orderCount: pb.orderCount,
      percentage: pb.percentage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'sales_amount': salesAmount,
      'order_count': orderCount,
      'percentage': percentage,
    };
  }

  proto.CategoryAnalytics toProto() {
    final pb = proto.CategoryAnalytics();
    pb.category = category;
    pb.salesAmount = salesAmount;
    pb.orderCount = orderCount;
    pb.percentage = percentage;
    return pb;
  }
}

class PaymentMethodAnalyticsModel extends PaymentMethodAnalytics {
  const PaymentMethodAnalyticsModel({
    required super.method,
    required super.amount,
    required super.count,
    required super.percentage,
  });

  factory PaymentMethodAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodAnalyticsModel(
      method: json['method'] ?? '',
      amount: (json['amount'] is num) ? json['amount'].toDouble() : 0.0,
      count: json['count'] ?? 0,
      percentage: (json['percentage'] is num) ? json['percentage'].toDouble() : 0.0,
    );
  }

  factory PaymentMethodAnalyticsModel.fromProto(proto.PaymentMethodAnalytics pb) {
    return PaymentMethodAnalyticsModel(
      method: pb.method,
      amount: pb.amount,
      count: pb.count,
      percentage: pb.percentage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'amount': amount,
      'count': count,
      'percentage': percentage,
    };
  }

  proto.PaymentMethodAnalytics toProto() {
    final pb = proto.PaymentMethodAnalytics();
    pb.method = method;
    pb.amount = amount;
    pb.count = count;
    pb.percentage = percentage;
    return pb;
  }
}

class OrderStatusAnalyticsModel extends OrderStatusAnalytics {
  const OrderStatusAnalyticsModel({
    required super.status,
    required super.count,
    required super.percentage,
  });

  factory OrderStatusAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return OrderStatusAnalyticsModel(
      status: json['status'] ?? '',
      count: json['count'] ?? 0,
      percentage: (json['percentage'] is num) ? json['percentage'].toDouble() : 0.0,
    );
  }

  factory OrderStatusAnalyticsModel.fromProto(proto.OrderStatusAnalytics pb) {
    return OrderStatusAnalyticsModel(
      status: pb.status,
      count: pb.count,
      percentage: pb.percentage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'count': count,
      'percentage': percentage,
    };
  }

  proto.OrderStatusAnalytics toProto() {
    final pb = proto.OrderStatusAnalytics();
    pb.status = status;
    pb.count = count;
    pb.percentage = percentage;
    return pb;
  }
}

class MonthlyRevenueDataModel extends MonthlyRevenueData {
  const MonthlyRevenueDataModel({
    required super.month,
    required super.year,
    required super.revenue,
    required super.orderCount,
  });

  factory MonthlyRevenueDataModel.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenueDataModel(
      month: json['month'] ?? '',
      year: json['year'] ?? 0,
      revenue: (json['revenue'] is num) ? json['revenue'].toDouble() : 0.0,
      orderCount: json['order_count'] ?? 0,
    );
  }

  factory MonthlyRevenueDataModel.fromProto(proto.MonthlyRevenueData pb) {
    return MonthlyRevenueDataModel(
      month: pb.month,
      year: pb.year,
      revenue: pb.revenue,
      orderCount: pb.orderCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'year': year,
      'revenue': revenue,
      'order_count': orderCount,
    };
  }

  proto.MonthlyRevenueData toProto() {
    final pb = proto.MonthlyRevenueData();
    pb.month = month;
    pb.year = year;
    pb.revenue = revenue;
    pb.orderCount = orderCount;
    return pb;
  }
}

class DailyRevenueDataModel extends DailyRevenueData {
  const DailyRevenueDataModel({
    required super.date,
    required super.revenue,
    required super.orderCount,
  });

  factory DailyRevenueDataModel.fromJson(Map<String, dynamic> json) {
    return DailyRevenueDataModel(
      date: json['date'] ?? '',
      revenue: (json['revenue'] is num) ? json['revenue'].toDouble() : 0.0,
      orderCount: json['order_count'] ?? 0,
    );
  }

  factory DailyRevenueDataModel.fromProto(proto.DailyRevenueData pb) {
    return DailyRevenueDataModel(
      date: pb.date,
      revenue: pb.revenue,
      orderCount: pb.orderCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'revenue': revenue,
      'order_count': orderCount,
    };
  }

  proto.DailyRevenueData toProto() {
    final pb = proto.DailyRevenueData();
    pb.date = date;
    pb.revenue = revenue;
    pb.orderCount = orderCount;
    return pb;
  }
}