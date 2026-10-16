import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../models/energy_models.dart';
import 'chart_container.dart';

class TopDevicesChart extends StatelessWidget {
  final List<DeviceConsumption> aparelhos;

  const TopDevicesChart({super.key, required this.aparelhos});

  @override
  Widget build(BuildContext context) {
    if (aparelhos.isEmpty) {
      return const ChartContainer(
        title: 'Principais aparelhos',
        subtitle: 'Participação no consumo',
        child: Center(child: Text('Aguardando medições dos aparelhos')),
      );
    }

    return ChartContainer(
      title: 'Principais aparelhos',
      subtitle: 'Participação no consumo',
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 35,
                  sectionsSpace: 2,
                  sections: [
                    for (final aparelho in aparelhos)
                      PieChartSectionData(
                        value: aparelho.porcentagem,
                        title: '${aparelho.porcentagem.toStringAsFixed(0)}%',
                        radius: 65,
                        titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final aparelho in aparelhos)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      aparelho.aparelho,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
