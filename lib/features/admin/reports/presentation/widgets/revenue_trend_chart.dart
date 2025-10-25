import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/report_entity.dart';

class RevenueTrendChart extends StatefulWidget {
  final List<MonthlyRevenueData> monthlyRevenue;
  final List<DailyRevenueData> dailyRevenue;
  final String period;

  const RevenueTrendChart({
    Key? key,
    required this.monthlyRevenue,
    required this.dailyRevenue,
    required this.period,
  }) : super(key: key);

  @override
  State<RevenueTrendChart> createState() => _RevenueTrendChartState();
}

class _RevenueTrendChartState extends State<RevenueTrendChart> {
  bool _showRevenue = true;
  bool _showOrders = true;
  int _touchedIndex = -1;
  final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final useMonthlyData = widget.period == 'year' || widget.period == 'quarter';
    final data = useMonthlyData ? widget.monthlyRevenue : widget.dailyRevenue;

    if (data.isEmpty) {
      return const Center(
        child: Text('No revenue trend data available'),
      );
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Revenue & Order Trend',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  _buildLegendItem(
                    color: Colors.blue,
                    label: 'Revenue',
                    isActive: _showRevenue,
                    onTap: () {
                      setState(() {
                        _showRevenue = !_showRevenue;
                      });
                    },
                  ),
                  SizedBox(width: 16.w),
                  _buildLegendItem(
                    color: Colors.green,
                    label: 'Orders',
                    isActive: _showOrders,
                    onTap: () {
                      setState(() {
                        _showOrders = !_showOrders;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // Chart
          Expanded(
            child: LineChart(
              _createChartData(data, useMonthlyData),
            ),
          ),
          SizedBox(height: 16.h),
          // Summary
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  context,
                  label: 'Total Revenue',
                  value: currencyFormat.format(data.map((d) =>
                  useMonthlyData ? (d as MonthlyRevenueData).revenue : (d as DailyRevenueData).revenue
                  ).reduce((a, b) => a + b)),
                  icon: Icons.attach_money,
                  color: Colors.blue,
                ),
                _buildSummaryItem(
                  context,
                  label: 'Total Orders',
                  value: data.map((d) =>
                  useMonthlyData ? (d as MonthlyRevenueData).orderCount : (d as DailyRevenueData).orderCount
                  ).reduce((a, b) => a + b).toString(),
                  icon: Icons.shopping_cart,
                  color: Colors.green,
                ),
                if (data.length > 1)
                  _buildSummaryItem(
                    context,
                    label: 'Avg Revenue/${useMonthlyData ? 'Month' : 'Day'}',
                    value: currencyFormat.format(
                        data.map((d) =>
                        useMonthlyData ? (d as MonthlyRevenueData).revenue : (d as DailyRevenueData).revenue
                        ).reduce((a, b) => a + b) / data.length
                    ),
                    icon: Icons.trending_up,
                    color: Colors.orange,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 12.w,
            height: 12.h,
            decoration: BoxDecoration(
              color: isActive ? color : Colors.grey[400],
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive ? null : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
      BuildContext context, {
        required String label,
        required String value,
        required IconData icon,
        required Color color,
      }) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16.sp),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  LineChartData _createChartData(List<dynamic> data, bool isMonthly) {
    final revenueSpots = <FlSpot>[];
    final orderSpots = <FlSpot>[];

    for (int i = 0; i < data.length; i++) {
      if (isMonthly) {
        final item = data[i] as MonthlyRevenueData;
        revenueSpots.add(FlSpot(i.toDouble(), item.revenue));
        orderSpots.add(FlSpot(i.toDouble(), item.orderCount.toDouble()));
      } else {
        final item = data[i] as DailyRevenueData;
        revenueSpots.add(FlSpot(i.toDouble(), item.revenue));
        orderSpots.add(FlSpot(i.toDouble(), item.orderCount.toDouble()));
      }
    }

    // Calculate max Y values for both revenue and orders
    final maxRevenue = revenueSpots.map((spot) => spot.y).reduce((a, b) => a > b ? a : b);
    final maxOrders = orderSpots.map((spot) => spot.y).reduce((a, b) => a > b ? a : b);

    // Ensure non-zero values
    final effectiveMaxRevenue = maxRevenue == 0 ? 1000.0 : maxRevenue;
    final effectiveMaxOrders = maxOrders == 0 ? 10.0 : maxOrders;

    return LineChartData(
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((LineBarSpot touchedSpot) {
              final isCurve1 = touchedSpot.barIndex == 0;
              final index = touchedSpot.x.toInt();
              if (index >= 0 && index < data.length) {
                final item = data[index];
                final value = isCurve1
                    ? currencyFormat.format(isMonthly
                    ? (item as MonthlyRevenueData).revenue
                    : (item as DailyRevenueData).revenue)
                    : (isMonthly
                    ? (item as MonthlyRevenueData).orderCount.toString()
                    : (item as DailyRevenueData).orderCount.toString());

                final label = isMonthly
                    ? '${(item as MonthlyRevenueData).month} ${(item as MonthlyRevenueData).year}'
                    : (item as DailyRevenueData).date;

                return LineTooltipItem(
                  '$label\n${isCurve1 ? "Revenue: " : "Orders: "}$value',
                  TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }
              return null;
            }).toList();
          },
        ),
        touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
          setState(() {
            if (touchResponse?.lineBarSpots != null &&
                touchResponse!.lineBarSpots!.isNotEmpty) {
              _touchedIndex = touchResponse.lineBarSpots![0].x.toInt();
            } else {
              _touchedIndex = -1;
            }
          });
        },
        handleBuiltInTouches: true,
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: effectiveMaxRevenue / 5,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey.withOpacity(0.2),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: _calculateXInterval(data.length),
            getTitlesWidget: (value, meta) {
              if (value.toInt() >= 0 && value.toInt() < data.length) {
                // Format the x-axis label
                String label;
                if (isMonthly) {
                  final item = data[value.toInt()] as MonthlyRevenueData;
                  label = item.month.substring(0, 3);
                } else {
                  final item = data[value.toInt()] as DailyRevenueData;
                  // Format date string to shorter version
                  try {
                    final date = DateTime.parse(item.date);
                    label = DateFormat('MMM d').format(date);
                  } catch (_) {
                    label = item.date;
                  }
                }

                return Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 10.sp,
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: effectiveMaxRevenue / 5,
            getTitlesWidget: (value, meta) {
              // Format currency values
              String text = '';
              if (value >= 1000000) {
                text = '${(value / 1000000).toStringAsFixed(1)}M';
              } else if (value >= 1000) {
                text = '${(value / 1000).toStringAsFixed(0)}K';
              } else {
                text = value.toStringAsFixed(0);
              }

              return Text(
                text,
                style: TextStyle(
                  color: Colors.blue,
                  fontSize: 10.sp,
                ),
              );
            },
            reservedSize: 40,
          ),
        ),
        rightTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: effectiveMaxOrders / 5,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 10.sp,
                ),
              );
            },
            reservedSize: 40,
          ),
        ),
        topTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.2)),
          left: BorderSide(color: Colors.grey.withOpacity(0.2)),
          right: BorderSide(color: Colors.grey.withOpacity(0.2)),
        ),
      ),
      minX: 0,
      maxX: data.length.toDouble() - 1,
      minY: 0,
      maxY: effectiveMaxRevenue * 1.1,
      lineBarsData: [
        // Revenue line
        if (_showRevenue)
          LineChartBarData(
            spots: revenueSpots,
            isCurved: true,
            color: Colors.blue,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: index == _touchedIndex ? 6 : 4,
                  color: Colors.blue,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blue.withOpacity(0.15),
            ),
          ),

        // Orders line (on secondary axis)
        if (_showOrders)
          LineChartBarData(
            spots: orderSpots.map((spot) =>
            // Scale the order count to fit on the same chart as revenue
            FlSpot(spot.x, spot.y * (effectiveMaxRevenue / effectiveMaxOrders))
            ).toList(),
            isCurved: true,
            color: Colors.green,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: index == _touchedIndex ? 6 : 4,
                  color: Colors.green,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.green.withOpacity(0.1),
            ),
          ),
      ],
    );
  }

  double _calculateXInterval(int dataLength) {
    if (dataLength <= 6) return 1;
    if (dataLength <= 12) return 2;
    if (dataLength <= 24) return 3;
    return (dataLength / 8).floor().toDouble();
  }
}