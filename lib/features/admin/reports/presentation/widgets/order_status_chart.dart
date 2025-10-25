import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../domain/entities/report_entity.dart';

class OrderStatusChart extends StatelessWidget {
  final List<OrderStatusAnalytics> orderStatusAnalytics;

  const OrderStatusChart({
    Key? key,
    required this.orderStatusAnalytics,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (orderStatusAnalytics.isEmpty) {
      return const Center(
        child: Text('No order status data available'),
      );
    }

    // Sort by count descending
    final sortedData = List<OrderStatusAnalytics>.from(orderStatusAnalytics)
      ..sort((a, b) => b.count.compareTo(a.count));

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
          Text(
            'Order Status Distribution',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 24.h),
          Expanded(
            child: Row(
              children: [
                // Bar Chart
                Expanded(
                  flex: 3,
                  child: BarChart(
                    BarChartData(
                      barGroups: _buildBarGroups(sortedData),
                      borderData: FlBorderData(
                        show: true,
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.grey.withOpacity(0.3),
                            width: 1,
                          ),
                          left: BorderSide(
                            color: Colors.grey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawHorizontalLine: true,
                        horizontalInterval: _calculateInterval(sortedData),
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey.withOpacity(0.2),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= 0 && value.toInt() < sortedData.length) {
                                return Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: Text(
                                    _formatStatus(sortedData[value.toInt()].status),
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                );
                              }
                              return const SizedBox();
                            },
                            reservedSize: 40,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 10.sp,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Data table - REMOVED COUNT COLUMN
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(
                    child: DataTable(
                      columnSpacing: 16.w,
                      columns: const [
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('%'), numeric: true),
                      ],
                      rows: sortedData.map((status) {
                        return DataRow(
                          cells: [
                            DataCell(Text(_formatStatus(status.status))),
                            DataCell(Text('${status.percentage.toStringAsFixed(1)}%')),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups(List<OrderStatusAnalytics> data) {
    final colors = [
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.red,
      Colors.purple,
      Colors.teal,
      Colors.pink,
    ];

    return List.generate(data.length, (index) {
      final status = data[index];
      final color = _getStatusColor(status.status, index, colors);

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: status.count.toDouble(),
            color: color,
            width: 20,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    });
  }

  double _calculateInterval(List<OrderStatusAnalytics> data) {
    if (data.isEmpty) return 1;
    final maxCount = data.map((s) => s.count).reduce((a, b) => a > b ? a : b);
    if (maxCount == 0) return 1;
    return maxCount / 5;
  }

  Color _getStatusColor(String status, int index, List<Color> colors) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'delivered':
        return Colors.green;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.orange;
      case 'cancelled':
      case 'failed':
        return Colors.red;
      case 'pending':
        return Colors.amber;
      case 'refunded':
        return Colors.purple;
      default:
        return index < colors.length ? colors[index] : Colors.grey;
    }
  }

  String _formatStatus(String status) {
    final words = status
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .split(' ');

    return words
        .map((word) => word.isNotEmpty
        ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
        : '')
        .join(' ');
  }
}