import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../domain/entities/dashboard_entity.dart';

class RevenueChart extends StatefulWidget {
  final List<SalesData> salesData;

  const RevenueChart({
    Key? key,
    required this.salesData,
  }) : super(key: key);

  @override
  State<RevenueChart> createState() => _RevenueChartState();
}

class _RevenueChartState extends State<RevenueChart> {
  int touchedIndex = -1;
  String selectedPeriod = '7D';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (widget.salesData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart,
              size: 64.sp,
              color: colors.textSecondary,
            ),
            SizedBox(height: 16.h),
            Text(
              'No revenue data available',
              style: TextStyle(
                fontSize: 16.sp,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daily Revenue Trend',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                _buildPeriodSelector(colors, isDarkMode),
              ],
            ),
            SizedBox(height: 20.h),
            Expanded(
              child: LineChart(
                _createLineChartData(context),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPeriodSelector(dynamic colors, bool isDarkMode) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withOpacity(0.08)
            : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPeriodButton('7D', colors, isDarkMode),
          _buildPeriodButton('1M', colors, isDarkMode),
          _buildPeriodButton('3M', colors, isDarkMode),
          _buildPeriodButton('1Y', colors, isDarkMode),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(String label, dynamic colors, bool isDarkMode) {
    final isSelected = selectedPeriod == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPeriod = label;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected
                ? Colors.white
                : isDarkMode
                ? Colors.white.withOpacity(0.7)
                : colors.textSecondary,
          ),
        ),
      ),
    );
  }

  LineChartData _createLineChartData(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Calculate max Y value
    final maxY = widget.salesData.isEmpty
        ? 1000.0
        : widget.salesData.map((data) => data.sales).reduce((a, b) => a > b ? a : b) * 1.2;

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: maxY / 5,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: isDarkMode
                ? Colors.white.withOpacity(0.08)
                : Colors.grey.withOpacity(0.15),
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
            interval: 1,
            getTitlesWidget: (value, meta) {
              if (value.toInt() >= 0 && value.toInt() < widget.salesData.length) {
                // Show only some dates to avoid crowding
                if (widget.salesData.length > 10 && value.toInt() % 2 != 0) {
                  return const SizedBox();
                }

                return Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    widget.salesData[value.toInt()].date,
                    style: TextStyle(
                      color: colors.textSecondary,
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
            interval: maxY / 5,
            getTitlesWidget: (value, meta) {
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
                  color: colors.textSecondary,
                  fontSize: 10.sp,
                ),
              );
            },
            reservedSize: 40,
          ),
        ),
        rightTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      borderData: FlBorderData(
        show: false,
      ),
      minX: 0,
      maxX: widget.salesData.length.toDouble() - 1,
      minY: 0,
      maxY: maxY,
      lineBarsData: [
        LineChartBarData(
          spots: widget.salesData
              .asMap()
              .entries
              .map((entry) => FlSpot(
            entry.key.toDouble(),
            entry.value.sales,
          ))
              .toList(),
          isCurved: true,
          color: colors.primary,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 4,
                color: colors.primary,
                strokeWidth: 2,
                strokeColor: isDarkMode ? colors.surface : Colors.white,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            color: colors.primary.withOpacity(isDarkMode ? 0.15 : 0.1),
            gradient: LinearGradient(
              colors: [
                colors.primary.withOpacity(isDarkMode ? 0.25 : 0.2),
                colors.primary.withOpacity(0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          tooltipPadding: EdgeInsets.all(8.w),
          tooltipMargin: 8,
          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
            return touchedBarSpots.map((barSpot) {
              final flSpot = barSpot;
              if (flSpot.x.toInt() >= 0 && flSpot.x.toInt() < widget.salesData.length) {
                final data = widget.salesData[flSpot.x.toInt()];
                return LineTooltipItem(
                  '${data.date}\nRs. ${data.sales.toStringAsFixed(0)}',
                  TextStyle(
                    color: isDarkMode ? Colors.black : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }
              return null;
            }).toList();
          },
        ),
        handleBuiltInTouches: true,
        getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
          return spotIndexes.map((spotIndex) {
            return TouchedSpotIndicatorData(
              FlLine(
                color: colors.primary.withOpacity(0.3),
                strokeWidth: 2,
                dashArray: [5, 5],
              ),
              FlDotData(
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 6,
                    color: colors.primary,
                    strokeWidth: 2,
                    strokeColor: isDarkMode ? colors.surface : Colors.white,
                  );
                },
              ),
            );
          }).toList();
        },
      ),
    );
  }
}