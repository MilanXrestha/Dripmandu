import 'package:equatable/equatable.dart';

class ReportEntity extends Equatable {
  final List<CategoryAnalytics> categoryAnalytics;
  final List<PaymentMethodAnalytics> paymentMethodAnalytics;
  final List<OrderStatusAnalytics> orderStatusAnalytics;
  final List<MonthlyRevenueData> monthlyRevenue;
  final List<DailyRevenueData> dailyRevenue;
  final Map<String, double> growthRates;

  const ReportEntity({
    required this.categoryAnalytics,
    required this.paymentMethodAnalytics,
    required this.orderStatusAnalytics,
    required this.monthlyRevenue,
    required this.dailyRevenue,
    required this.growthRates,
  });

  factory ReportEntity.empty() => const ReportEntity(
    categoryAnalytics: [],
    paymentMethodAnalytics: [],
    orderStatusAnalytics: [],
    monthlyRevenue: [],
    dailyRevenue: [],
    growthRates: {},
  );

  ReportEntity copyWith({
    List<CategoryAnalytics>? categoryAnalytics,
    List<PaymentMethodAnalytics>? paymentMethodAnalytics,
    List<OrderStatusAnalytics>? orderStatusAnalytics,
    List<MonthlyRevenueData>? monthlyRevenue,
    List<DailyRevenueData>? dailyRevenue,
    Map<String, double>? growthRates,
  }) {
    return ReportEntity(
      categoryAnalytics: categoryAnalytics ?? this.categoryAnalytics,
      paymentMethodAnalytics: paymentMethodAnalytics ?? this.paymentMethodAnalytics,
      orderStatusAnalytics: orderStatusAnalytics ?? this.orderStatusAnalytics,
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      dailyRevenue: dailyRevenue ?? this.dailyRevenue,
      growthRates: growthRates ?? this.growthRates,
    );
  }

  @override
  List<Object?> get props => [
    categoryAnalytics,
    paymentMethodAnalytics,
    orderStatusAnalytics,
    monthlyRevenue,
    dailyRevenue,
    growthRates,
  ];
}

class CategoryAnalytics extends Equatable {
  final String category;
  final double salesAmount;
  final int orderCount;
  final double percentage;

  const CategoryAnalytics({
    required this.category,
    required this.salesAmount,
    required this.orderCount,
    required this.percentage,
  });

  @override
  List<Object?> get props => [category, salesAmount, orderCount, percentage];
}

class PaymentMethodAnalytics extends Equatable {
  final String method;
  final double amount;
  final int count;
  final double percentage;

  const PaymentMethodAnalytics({
    required this.method,
    required this.amount,
    required this.count,
    required this.percentage,
  });

  @override
  List<Object?> get props => [method, amount, count, percentage];
}

class OrderStatusAnalytics extends Equatable {
  final String status;
  final int count;
  final double percentage;

  const OrderStatusAnalytics({
    required this.status,
    required this.count,
    required this.percentage,
  });

  @override
  List<Object?> get props => [status, count, percentage];
}

class MonthlyRevenueData extends Equatable {
  final String month;
  final int year;
  final double revenue;
  final int orderCount;

  const MonthlyRevenueData({
    required this.month,
    required this.year,
    required this.revenue,
    required this.orderCount,
  });

  @override
  List<Object?> get props => [month, year, revenue, orderCount];
}

class DailyRevenueData extends Equatable {
  final String date;
  final double revenue;
  final int orderCount;

  const DailyRevenueData({
    required this.date,
    required this.revenue,
    required this.orderCount,
  });

  @override
  List<Object?> get props => [date, revenue, orderCount];
}