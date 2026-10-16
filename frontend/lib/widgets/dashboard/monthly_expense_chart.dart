import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/energy_models.dart';
import 'chart_container.dart';

class MonthlyExpenseChart extends StatelessWidget {
  final List<MonthlyExpense> gastos;
  final double previsao;

  const MonthlyExpenseChart({
    super.key,
    required this.gastos,
    required this.previsao,
  });

  static const List<String> _meses = [
    'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
    'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (gastos.isEmpty) {
      return ChartContainer(
        title: 'Gasto Mensal e Previsão',
        subtitle: 'Histórico semestral com projeção de consumo',
        dotColor: AppTheme.accentGreen,
        child: const Center(child: Text('Aguardando medições')),
      );
    }

    final ultimoGasto = gastos.last.valor;
    final ultimoMes = gastos.last.mes;

    final idxMesAtual = _meses.indexWhere(
      (m) => m.toLowerCase() == ultimoMes.toLowerCase(),
    );
    final proximoMesNome = idxMesAtual != -1
        ? _meses[(idxMesAtual + 1) % 12]
        : 'Prev';

    final diff = ultimoGasto > 0
        ? ((previsao - ultimoGasto) / ultimoGasto) * 100
        : 0.0;
    final isReducao = diff <= 0;

    final valores = [...gastos.map((e) => e.valor), previsao];
    final maxValue = valores.reduce((a, b) => a > b ? a : b);
    final limiteY = maxValue > 0 ? maxValue * 1.25 : 100.0;

    return ChartContainer(
      title: 'Gasto Mensal e Previsão',
      subtitle: 'Histórico com projeção de consumo pontilhada',
      dotColor: AppTheme.accentGreen,
      headerAction: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 3,
            decoration: BoxDecoration(
              color: AppTheme.accentGreen,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            'Realizado',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Row(
            children: [
              for (int i = 0; i < 3; i++) ...[
                Container(
                  width: 3.5,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                if (i < 2) const SizedBox(width: 2.5),
              ],
            ],
          ),
          const SizedBox(width: 5),
          Text(
            'Previsão',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildKpiItem(
                label: 'MÊS ATUAL (${ultimoMes.toUpperCase()})',
                value: 'R\$ ${_formatarValor(ultimoGasto)}',
                valueColor: AppTheme.accentGreen,
                theme: theme,
              ),
              _buildKpiItem(
                label: 'PROJEÇÃO (${proximoMesNome.toUpperCase()})',
                value: 'R\$ ${_formatarValor(previsao)}',
                valueColor: AppTheme.secondaryColor,
                theme: theme,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TENDÊNCIA ESTIMADA',
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isReducao ? Icons.trending_down : Icons.trending_up,
                        size: 15,
                        color: isReducao
                            ? AppTheme.accentGreen
                            : const Color(0xFFE57373),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(2)}%',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isReducao
                              ? AppTheme.accentGreen
                              : const Color(0xFFE57373),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Gráfico de Linha
          Expanded(
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: limiteY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: limiteY / 3,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.05),
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) =>
                        isDark ? const Color(0xFF1E2430) : Colors.white,
                    tooltipRoundedRadius: 8,
                    tooltipBorder: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.08),
                    ),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final isForecast = spot.barIndex == 1;
                        return LineTooltipItem(
                          'R\$ ${spot.y.toStringAsFixed(2)}${isForecast ? ' (Prev.)' : ''}',
                          TextStyle(
                            color: isForecast
                                ? AppTheme.secondaryColor
                                : AppTheme.accentGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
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
                      reservedSize: 38,
                      interval: limiteY / 3,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox();
                        return Text(
                          value >= 1000
                              ? '${(value / 1000).toStringAsFixed(0)}k'
                              : value.toInt().toString(),
                          style: TextStyle(
                            fontSize: 9,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < gastos.length) {
                          final isLast = index == gastos.length - 1;
                          return Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              isLast
                                  ? '${gastos[index].mes} (Atual)'
                                  : gastos[index].mes,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight:
                                    isLast ? FontWeight.bold : FontWeight.normal,
                                color: isLast
                                    ? AppTheme.accentGreen
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        }
                        if (index == gastos.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              proximoMesNome,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.secondaryColor,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (int i = 0; i < gastos.length; i++)
                        FlSpot(i.toDouble(), gastos[i].valor),
                    ],
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: AppTheme.accentGreen,
                    barWidth: 2.5,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 3.5,
                          color: AppTheme.accentGreen,
                          strokeColor: theme.cardTheme.color ??
                              theme.colorScheme.surface,
                          strokeWidth: 2,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppTheme.accentGreen.withValues(alpha: 0.28),
                          AppTheme.accentGreen.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                  LineChartBarData(
                    spots: [
                      FlSpot((gastos.length - 1).toDouble(), gastos.last.valor),
                      FlSpot(gastos.length.toDouble(), previsao),
                    ],
                    isCurved: true,
                    curveSmoothness: 0.35,
                    color: AppTheme.secondaryColor,
                    barWidth: 2.5,
                    dashArray: [6, 4],
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 3.5,
                          color: AppTheme.secondaryColor,
                          strokeColor: theme.cardTheme.color ??
                              theme.colorScheme.surface,
                          strokeWidth: 2,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatarValor(double valor) {
    if (valor >= 1000) {
      return valor.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]}.',
          );
    }
    return valor.toStringAsFixed(2);
  }

  Widget _buildKpiItem({
    required String label,
    required String value,
    required Color valueColor,
    required ThemeData theme,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
