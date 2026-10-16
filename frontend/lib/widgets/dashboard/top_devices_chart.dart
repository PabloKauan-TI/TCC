import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/energy_models.dart';
import 'chart_container.dart';

class TopDevicesChart extends StatelessWidget {
  final List<DeviceConsumption> aparelhos;

  const TopDevicesChart({super.key, required this.aparelhos});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (aparelhos.isEmpty) {
      return ChartContainer(
        title: 'Top 5 Aparelhos Críticos',
        subtitle: 'Equipamentos industriais com maior consumo cumulativo',
        dotColor: AppTheme.chartAmber,
        child: const Center(child: Text('Aguardando medições dos aparelhos')),
      );
    }

    final topAparelhos = aparelhos.take(5).toList();
    final top1 = topAparelhos.first;
    final somaCritica = topAparelhos
        .map((e) => e.porcentagem)
        .fold(0.0, (a, b) => a + b)
        .clamp(0.0, 100.0);

    return ChartContainer(
      title: 'Top 5 Aparelhos Críticos',
      subtitle: 'Equipamentos industriais com maior consumo cumulativo',
      dotColor: AppTheme.chartAmber,
      headerAction: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
          ),
        ),
        child: Text(
          'Fator Crítico ${somaCritica.toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 9,
            child: Center(
              child: SizedBox(
                width: 140,
                height: 140,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        centerSpaceRadius: 40,
                        sectionsSpace: 3,
                        startDegreeOffset: -90,
                        sections: [
                          for (int i = 0; i < topAparelhos.length; i++)
                            PieChartSectionData(
                              value: topAparelhos[i].porcentagem,
                              showTitle: false,
                              color: AppTheme.chartPalette[
                                  i % AppTheme.chartPalette.length],
                              radius: 20,
                            ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'TOP 1',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '${top1.porcentagem.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 70),
                          child: Text(
                            top1.aparelho,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 11,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < topAparelhos.length; i++)
                  _buildDeviceItem(
                    item: topAparelhos[i],
                    color: AppTheme.chartPalette[
                        i % AppTheme.chartPalette.length],
                    theme: theme,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceItem({
    required DeviceConsumption item,
    required Color color,
    required ThemeData theme,
  }) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            item.aparelho,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '${item.porcentagem.toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            item.consumoKwh != null && item.consumoKwh! > 0
                ? '${_formatarNumero(item.consumoKwh!)} kWh'
                : '${item.porcentagem.toStringAsFixed(0)}% ref',
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  static String _formatarNumero(double valor) {
    if (valor >= 1000) {
      return valor.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]}.',
          );
    }
    return valor.toStringAsFixed(1);
  }
}
