import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/terminal_reading_model.dart';
import '../dashboard/chart_container.dart';

class TerminalPowerChart extends StatelessWidget {
  final List<TerminalReadingModel> readings;
  final double averagePower;
  final double maxPower;

  const TerminalPowerChart({
    super.key,
    required this.readings,
    required this.averagePower,
    required this.maxPower,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (readings.isEmpty) {
      return ChartContainer(
        title: 'Potência Ativa (W)',
        subtitle: 'Curva de carga ao longo das medições',
        dotColor: AppTheme.accentGreen,
        child: const Center(
          child: Text('Nenhuma medição registrada.'),
        ),
      );
    }

    final sorted = List<TerminalReadingModel>.from(readings)
      ..sort((a, b) => a.data.compareTo(b.data));

    final spots = <FlSpot>[];
    for (int i = 0; i < sorted.length; i++) {
      spots.add(FlSpot(i.toDouble(), sorted[i].power));
    }

    final computedMax = max(maxPower * 1.15, 100.0);

    return ChartContainer(
      title: 'Potência Ativa (W)',
      subtitle: 'Curva de carga em tempo real',
      dotColor: AppTheme.accentGreen,
      headerAction: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPill(
            label: 'Média',
            value: '${averagePower.toStringAsFixed(1)} W',
            color: AppTheme.secondaryColor,
            isDark: isDark,
          ),
          const SizedBox(width: 8),
          _buildPill(
            label: 'Pico',
            value: '${maxPower.toStringAsFixed(1)} W',
            color: AppTheme.accentGreen,
            isDark: isDark,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 12.0, right: 12.0, bottom: 4.0),
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: computedMax,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: (computedMax / 4).clamp(20, 5000).toDouble(),
              getDrawingHorizontalLine: (value) => FlLine(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.06),
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 46,
                  interval: (computedMax / 4).clamp(20, 5000).toDouble(),
                  getTitlesWidget: (val, meta) {
                    if (val == meta.max) return const SizedBox.shrink();
                    return Text(
                      '${val.toInt()}W',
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
                    final item = idx >= 0 && idx < sorted.length ? sorted[idx] : null;
                    final timeStr = item != null
                        ? '${item.data.hour.toString().padLeft(2, '0')}:${item.data.minute.toString().padLeft(2, '0')}'
                        : '';
                    return LineTooltipItem(
                      '${spot.y.toStringAsFixed(1)} W\n$timeStr',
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
                curveSmoothness: 0.25,
                color: AppTheme.accentGreen,
                barWidth: 2.5,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: spots.length <= 15,
                  getDotPainter: (spot, pct, bar, idx) {
                    return FlDotCirclePainter(
                      radius: 3,
                      color: AppTheme.accentGreen,
                      strokeColor: isDark ? Colors.black : Colors.white,
                      strokeWidth: 1.5,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentGreen.withValues(alpha: 0.35),
                      AppTheme.accentGreen.withValues(alpha: 0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPill({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            '$label: $value',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
