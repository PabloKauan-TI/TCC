import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/terminal_reading_model.dart';
import '../dashboard/chart_container.dart';

class TerminalPowerFactorChart extends StatelessWidget {
  final List<TerminalReadingModel> readings;
  final double averagePf;
  final bool isPfCompliant;

  const TerminalPowerFactorChart({
    super.key,
    required this.readings,
    required this.averagePf,
    required this.isPfCompliant,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (readings.isEmpty) {
      return ChartContainer(
        title: 'Fator de Potência (FP)',
        subtitle: 'Eficiência e conformidade regulatória ANEEL',
        dotColor: AppTheme.chartTeal,
        child: const Center(child: Text('Sem medições registradas.')),
      );
    }

    final sorted = List<TerminalReadingModel>.from(readings)
      ..sort((a, b) => a.data.compareTo(b.data));

    final spots = <FlSpot>[];
    for (int i = 0; i < sorted.length; i++) {
      spots.add(FlSpot(i.toDouble(), sorted[i].pf));
    }

    return ChartContainer(
      title: 'Fator de Potência (FP)',
      subtitle: 'Eficiência do circuito e conformidade (Mín. 0.92)',
      dotColor: isPfCompliant ? AppTheme.accentGreen : Colors.orangeAccent,
      headerAction: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: (isPfCompliant ? Colors.green : Colors.orangeAccent)
              .withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPfCompliant ? Icons.check_circle : Icons.warning_amber,
              size: 14,
              color: isPfCompliant ? Colors.green : Colors.orangeAccent,
            ),
            const SizedBox(width: 4),
            Text(
              isPfCompliant ? 'Conforme ANEEL' : 'Baixo FP (< 0.92)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isPfCompliant ? Colors.green : Colors.orangeAccent,
              ),
            ),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 12.0, right: 12.0, bottom: 4.0),
        child: LineChart(
          LineChartData(
            minY: 0.80,
            maxY: 1.02,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 0.05,
              getDrawingHorizontalLine: (value) {
                // Destaca a linha de referência 0.92
                if ((value - 0.92).abs() < 0.01) {
                  return FlLine(
                    color: Colors.redAccent.withValues(alpha: 0.5),
                    strokeWidth: 1.5,
                    dashArray: [6, 4],
                  );
                }
                return FlLine(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.06),
                  strokeWidth: 1,
                );
              },
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 38,
                  interval: 0.05,
                  getTitlesWidget: (val, meta) {
                    return Text(
                      val.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  interval: max(1.0, (sorted.length / 5).floorToDouble()),
                  getTitlesWidget: (val, meta) {
                    final idx = val.toInt();
                    if (idx < 0 || idx >= sorted.length) return const SizedBox.shrink();
                    final itemTime = sorted[idx].data;
                    final hourStr = '${itemTime.hour.toString().padLeft(2, '0')}:${itemTime.minute.toString().padLeft(2, '0')}';
                    return Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        hourStr,
                        style: TextStyle(
                          fontSize: 10,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => isDark ? const Color(0xFF2B2B36) : Colors.white,
                tooltipBorder: BorderSide(
                  color: isDark ? Colors.white12 : Colors.black12,
                ),
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    final idx = spot.x.toInt();
                    final freq = idx >= 0 && idx < sorted.length ? sorted[idx].frequency : 60.0;
                    return LineTooltipItem(
                      'FP: ${spot.y.toStringAsFixed(2)}\nFreq: ${freq.toStringAsFixed(1)} Hz',
                      TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: theme.colorScheme.onSurface,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.2,
                color: isPfCompliant ? AppTheme.chartTeal : Colors.orangeAccent,
                barWidth: 2.5,
                dotData: FlDotData(
                  show: spots.length <= 15,
                  getDotPainter: (spot, pct, bar, idx) {
                    return FlDotCirclePainter(
                      radius: 3,
                      color: isPfCompliant ? AppTheme.chartTeal : Colors.orangeAccent,
                      strokeColor: isDark ? Colors.black : Colors.white,
                      strokeWidth: 1.5,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  color: (isPfCompliant ? AppTheme.chartTeal : Colors.orangeAccent)
                      .withValues(alpha: 0.12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
