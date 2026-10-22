import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/terminal_reading_model.dart';
import '../dashboard/chart_container.dart';

class TerminalVoltageCurrentChart extends StatefulWidget {
  final List<TerminalReadingModel> readings;

  const TerminalVoltageCurrentChart({
    super.key,
    required this.readings,
  });

  @override
  State<TerminalVoltageCurrentChart> createState() =>
      _TerminalVoltageCurrentChartState();
}

class _TerminalVoltageCurrentChartState
    extends State<TerminalVoltageCurrentChart> {
  bool _showVoltage = true;
  bool _showCurrent = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (widget.readings.isEmpty) {
      return ChartContainer(
        title: 'Tensão (V) e Corrente (A)',
        subtitle: 'Estabilidade da rede elétrica e consumo',
        dotColor: AppTheme.chartBlue,
        child: const Center(child: Text('Sem medições registradas.')),
      );
    }

    final sorted = List<TerminalReadingModel>.from(widget.readings)
      ..sort((a, b) => a.data.compareTo(b.data));

    final voltageSpots = <FlSpot>[];
    final currentSpots = <FlSpot>[];

    double minV = double.infinity;
    double maxV = 0.0;
    double maxA = 0.0;

    for (int i = 0; i < sorted.length; i++) {
      final v = sorted[i].voltage;
      final a = sorted[i].current;
      voltageSpots.add(FlSpot(i.toDouble(), v));
      currentSpots.add(FlSpot(i.toDouble(), a));

      if (v < minV) minV = v;
      if (v > maxV) maxV = v;
      if (a > maxA) maxA = a;
    }

    final chartMinY = max(0.0, minV - 20.0);
    final chartMaxY = max(maxV + 15.0, 250.0);

    return ChartContainer(
      title: 'Tensão (V) e Corrente (A)',
      subtitle: 'Monitoramento da estabilidade de alimentação',
      dotColor: AppTheme.chartBlue,
      headerAction: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilterChip(
            label: const Text('Tensão (V)', style: TextStyle(fontSize: 11)),
            selected: _showVoltage,
            avatar: const CircleAvatar(
              backgroundColor: AppTheme.chartBlue,
              radius: 4,
            ),
            visualDensity: VisualDensity.compact,
            onSelected: (val) {
              if (!val && !_showCurrent) return;
              setState(() => _showVoltage = val);
            },
          ),
          const SizedBox(width: 6),
          FilterChip(
            label: const Text('Corrente (A)', style: TextStyle(fontSize: 11)),
            selected: _showCurrent,
            avatar: const CircleAvatar(
              backgroundColor: AppTheme.chartAmber,
              radius: 4,
            ),
            visualDensity: VisualDensity.compact,
            onSelected: (val) {
              if (!val && !_showVoltage) return;
              setState(() => _showCurrent = val);
            },
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 12.0, right: 12.0, bottom: 4.0),
        child: LineChart(
          LineChartData(
            minY: chartMinY,
            maxY: chartMaxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 25,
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
                  reservedSize: 42,
                  interval: 30,
                  getTitlesWidget: (val, meta) {
                    return Text(
                      '${val.toInt()}V',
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
                    final isVoltageLine = spot.bar.color == AppTheme.chartBlue;
                    if (isVoltageLine) {
                      return LineTooltipItem(
                        'Tensão: ${spot.y.toStringAsFixed(1)} V',
                        const TextStyle(
                          color: AppTheme.chartBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    } else {
                      // Normaliza de volta para corrente original
                      final currentVal = ((spot.y - chartMinY) / (chartMaxY - chartMinY)) * max(maxA, 1.0);
                      return LineTooltipItem(
                        'Corrente: ${currentVal.toStringAsFixed(2)} A',
                        const TextStyle(
                          color: AppTheme.chartAmber,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    }
                  }).toList();
                },
              ),
            ),
            lineBarsData: [
              if (_showVoltage)
                LineChartBarData(
                  spots: voltageSpots,
                  isCurved: true,
                  curveSmoothness: 0.25,
                  color: AppTheme.chartBlue,
                  barWidth: 2.5,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.chartBlue.withValues(alpha: 0.08),
                  ),
                ),
              if (_showCurrent)
                // Escala a corrente para o mesmo eixo visual proporcional
                LineChartBarData(
                  spots: currentSpots.map((s) {
                    final scaledY = chartMinY + (s.y / max(maxA, 1.0)) * (chartMaxY - chartMinY) * 0.75;
                    return FlSpot(s.x, scaledY);
                  }).toList(),
                  isCurved: true,
                  curveSmoothness: 0.25,
                  color: AppTheme.chartAmber,
                  barWidth: 2.5,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.chartAmber.withValues(alpha: 0.06),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
