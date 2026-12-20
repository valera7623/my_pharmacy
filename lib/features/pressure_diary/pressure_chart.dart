import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_dates.dart';
import 'pressure_reading.dart';

/// Простой крупный график систолического и диастолического давления.
class PressureChart extends StatelessWidget {
  const PressureChart({super.key, required this.readings});

  final List<PressureReading> readings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cutoff = DateTime.now().subtract(
      const Duration(days: AppConstants.chartDays),
    );
    final points = [
      for (final reading in readings.reversed)
        if (!reading.measuredAt.isBefore(cutoff)) reading,
    ];

    if (points.length < 2) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'График появится после двух измерений за последние ${AppConstants.chartDays} дней.',
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    }

    final systolicColor = AppColors.sectionPressure(theme.brightness);
    final diastolicColor = theme.brightness == Brightness.dark
        ? AppColors.seaNight
        : AppColors.sea;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 12),
              child: Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _Legend(color: systolicColor, label: 'Верхнее'),
                  _Legend(color: diastolicColor, label: 'Нижнее'),
                ],
              ),
            ),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  minY: 40,
                  maxY: 200,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 20,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: theme.colorScheme.outlineVariant,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        interval: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: theme.textTheme.bodyMedium,
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        interval: (points.length / 3).clamp(1, 6).toDouble(),
                        getTitlesWidget: (value, meta) {
                          final index = value.round();
                          if (index < 0 || index >= points.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              AppDates.dayMonth(points[index].measuredAt),
                              style: theme.textTheme.bodySmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    _line(
                      color: systolicColor,
                      spots: [
                        for (var i = 0; i < points.length; i++)
                          FlSpot(i.toDouble(), points[i].systolic.toDouble()),
                      ],
                    ),
                    _line(
                      color: diastolicColor,
                      spots: [
                        for (var i = 0; i < points.length; i++)
                          FlSpot(i.toDouble(), points[i].diastolic.toDouble()),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartBarData _line({required Color color, required List<FlSpot> spots}) {
    return LineChartBarData(
      spots: spots,
      isCurved: false,
      color: color,
      barWidth: 4,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, bar, index) {
          return FlDotCirclePainter(radius: 5, color: color, strokeWidth: 0);
        },
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
