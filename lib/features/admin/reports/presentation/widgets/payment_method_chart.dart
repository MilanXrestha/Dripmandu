import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/report_entity.dart';

class PaymentMethodChart extends StatefulWidget {
  final List<PaymentMethodAnalytics> paymentMethodAnalytics;

  const PaymentMethodChart({
    Key? key,
    required this.paymentMethodAnalytics,
  }) : super(key: key);

  @override
  State<PaymentMethodChart> createState() => _PaymentMethodChartState();
}

class _PaymentMethodChartState extends State<PaymentMethodChart> {
  int touchedIndex = -1;
  final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    if (widget.paymentMethodAnalytics.isEmpty) {
      return const Center(
        child: Text('No payment method data available'),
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
          Text(
            'Payment Method Distribution',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16.h),
          Expanded(
            child: Row(
              children: [
                // Donut Chart
                Expanded(
                  flex: 3,
                  child: PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (FlTouchEvent event, pieTouchResponse) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                pieTouchResponse == null ||
                                pieTouchResponse.touchedSection == null) {
                              touchedIndex = -1;
                              return;
                            }
                            touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                          });
                        },
                      ),
                      borderData: FlBorderData(show: false),
                      sectionsSpace: 2,
                      centerSpaceRadius: 60,
                      sections: _buildPieChartSections(),
                    ),
                  ),
                ),

                // Legend and Data
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Legend
                      ...widget.paymentMethodAnalytics.asMap().entries.map(
                            (entry) => _buildLegendItem(entry.key, entry.value),
                      ),
                      SizedBox(height: 16.h),
                      // Data summary
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Transactions',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              widget.paymentMethodAnalytics
                                  .map((e) => e.count)
                                  .reduce((a, b) => a + b)
                                  .toString(),
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Total Amount',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              currencyFormat.format(
                                widget.paymentMethodAnalytics
                                    .map((e) => e.amount)
                                    .reduce((a, b) => a + b),
                              ),
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          // Data table - REMOVED COUNT COLUMN
          SizedBox(
            height: 180.h,
            child: SingleChildScrollView(
              child: DataTable(
                columnSpacing: 16.w,
                columns: const [
                  DataColumn(label: Text('Method')),
                  DataColumn(label: Text('Amount'), numeric: true),
                  DataColumn(label: Text('Percentage'), numeric: true),
                ],
                rows: widget.paymentMethodAnalytics.map((method) {
                  return DataRow(
                    cells: [
                      DataCell(Text(_formatMethodName(method.method))),
                      DataCell(Text(currencyFormat.format(method.amount))),
                      DataCell(Text('${method.percentage.toStringAsFixed(1)}%')),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections() {
    final colors = {
      'card': Colors.blue,
      'cod': Colors.green,
      'paypal': Colors.indigo,
      'esewa': Colors.purple,
      'khalti': Colors.deepPurple,
      'ime': Colors.orange,
    };

    return List.generate(widget.paymentMethodAnalytics.length, (i) {
      final isTouched = i == touchedIndex;
      final fontSize = isTouched ? 20.0 : 16.0;
      final radius = isTouched ? 110.0 : 100.0;
      final method = widget.paymentMethodAnalytics[i];

      final color = colors[method.method.toLowerCase()] ??
          Colors.primaries[i % Colors.primaries.length];

      return PieChartSectionData(
        color: color,
        value: method.percentage,
        title: '${method.percentage.toStringAsFixed(1)}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    });
  }

  Widget _buildLegendItem(int index, PaymentMethodAnalytics method) {
    final colors = {
      'card': Colors.blue,
      'cod': Colors.green,
      'paypal': Colors.indigo,
      'esewa': Colors.purple,
      'khalti': Colors.deepPurple,
      'ime': Colors.orange,
    };

    final color = colors[method.method.toLowerCase()] ??
        Colors.primaries[index % Colors.primaries.length];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Container(
            width: 16.w,
            height: 16.h,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              _formatMethodName(method.method),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: index == touchedIndex ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            '${method.percentage.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  String _formatMethodName(String method) {
    switch (method.toLowerCase()) {
      case 'cod':
        return 'Cash on Delivery';
      case 'esewa':
        return 'eSewa';
      case 'khalti':
        return 'Khalti';
      case 'ime':
        return 'IME Pay';
      default:
        final words = method.replaceAll('_', ' ').replaceAll('-', ' ').split(' ');
        return words.map((word) => word.isNotEmpty ?
        '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}' : '').join(' ');
    }
  }
}