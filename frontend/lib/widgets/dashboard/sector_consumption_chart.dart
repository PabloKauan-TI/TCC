import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../models/energy_models.dart';
import 'chart_container.dart';

class SectorConsumptionChart extends StatelessWidget {
  final List<SectorConsumption> setores;

  const SectorConsumptionChart({super.key, required this.setores});

  @override
  Widget build(BuildContext context) {
    if (setores.isEmpty) {
      return const ChartContainer(
        title: 'Consumo por setor',
        subtitle: 'Participação no consumo total',
        child: Center(child: Text('Nenhum setor cadastrado')),
      );
    }

    return ChartContainer(
      title: 'Consumo por setor',
      subtitle: 'Participação no consumo total',
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: 100,
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 35)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= setores.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      setores[index].setor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 9),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (int i = 0; i < setores.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: setores[i].porcentagem,
                    width: 25,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
