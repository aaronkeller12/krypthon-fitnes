import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/stats_model.dart';
import '../theme/app_theme.dart';

class WeightChart extends StatelessWidget {
  final List<WeightPoint> points;
  final String title;

  const WeightChart({
    super.key,
    required this.points,
    this.title = 'EVOLUCIÓN DE PESO',
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return _empty(context);
    }

    final minY = points.map((p) => p.weight).reduce((a, b) => a < b ? a : b);
    final maxY = points.map((p) => p.weight).reduce((a, b) => a > b ? a : b);
    final padding = (maxY - minY) < 1 ? 2.0 : (maxY - minY) * 0.2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.grey,
                  letterSpacing: 1.5,
                  fontSize: 11,
                ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minY: minY - padding,
                maxY: maxY + padding,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.cardBorder,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, _) => Text(
                        '${value.toStringAsFixed(0)}',
                        style: const TextStyle(
                            color: AppColors.grey, fontSize: 10),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: points.length > 6
                          ? (points.length / 5).ceilToDouble()
                          : 1,
                      getTitlesWidget: (value, _) {
                        final i = value.toInt();
                        if (i < 0 || i >= points.length) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          DateFormat('d/M').format(points[i].date),
                          style: const TextStyle(
                              color: AppColors.grey, fontSize: 9),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      points.length,
                      (i) => FlSpot(i.toDouble(), points[i].weight),
                    ),
                    isCurved: true,
                    color: AppColors.neonGreen,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      getDotPainter: (_, __, ___, ____) =>
                          FlDotCirclePainter(
                        radius: 4,
                        color: AppColors.neonGreen,
                        strokeColor: AppColors.background,
                        strokeWidth: 2,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.neonGreen.withOpacity(0.25),
                          AppColors.neonGreen.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.surfaceLight,
                    getTooltipItems: (spots) => spots.map((s) {
                      final i = s.spotIndex;
                      return LineTooltipItem(
                        '${points[i].weight.toStringAsFixed(1)} kg\n',
                        const TextStyle(
                          color: AppColors.neonGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                        children: [
                          TextSpan(
                            text: DateFormat('dd MMM').format(points[i].date),
                            style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 11,
                                fontWeight: FontWeight.normal),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            const Icon(Icons.show_chart, size: 40, color: AppColors.greyDark),
            const SizedBox(height: 10),
            Text('Sin datos de peso aún',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
}
