import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    if (gastos.isEmpty) {
      return const ChartContainer(
        title: 'Gasto mensal',
        subtitle: 'Histórico e previsão',
        child: Center(child: Text('Aguardando medições')),
      );
    }

    final valores = [...gastos.map((e) => e.valor), previsao];
    final maxValue = valores.reduce((a, b) => a > b ? a : b);
    final limiteY = maxValue > 0 ? maxValue * 1.2 : 100.0;

    return ChartContainer(
      title: 'Gasto mensal',
      subtitle: 'Histórico e previsão',
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: limiteY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: limiteY / 4,
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 45,
                getTitlesWidget: (value, meta) {
                  return Text(
                    'R\$ ${value.toInt()}',
                    style: const TextStyle(fontSize: 9),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < gastos.length) {
                    return Text(gastos[index].mes, style: const TextStyle(fontSize: 9));
                  }
                  if (index == gastos.length) {
                    return const Text(
                      'Prev.',
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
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
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: true),
            ),
            LineChartBarData(
              spots: [
                FlSpot((gastos.length - 1).toDouble(), gastos.last.valor),
                FlSpot(gastos.length.toDouble(), previsao),
              ],
              isCurved: true,
              barWidth: 3,
              dashArray: [8, 5],
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
