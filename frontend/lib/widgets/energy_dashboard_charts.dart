import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class MonthlyExpense {
  final String mes;
  final double valor;

  MonthlyExpense({required this.mes, required this.valor});
}

class SectorConsumption {
  final String setor;
  final double porcentagem;

  SectorConsumption({required this.setor, required this.porcentagem});
}

class DeviceConsumption {
  final String aparelho;
  final double porcentagem;

  DeviceConsumption({required this.aparelho, required this.porcentagem});
}

class EnergyDashboardCharts extends StatelessWidget {
  final List<MonthlyExpense> gastosMensais;
  final double previsaoProximoMes;

  final List<SectorConsumption> consumoSetores;

  final List<DeviceConsumption> principaisAparelhos;

  final double gastoAtual;
  final double limiteMensal;

  const EnergyDashboardCharts({
    super.key,
    required this.gastosMensais,
    required this.previsaoProximoMes,
    required this.consumoSetores,
    required this.principaisAparelhos,
    required this.gastoAtual,
    required this.limiteMensal,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final charts = [
          _MonthlyExpenseChart(
            gastos: gastosMensais,
            previsao: previsaoProximoMes,
          ),
          _SectorConsumptionChart(setores: consumoSetores),
          _TopDevicesChart(aparelhos: principaisAparelhos),
          _FinancialSummary(gastoAtual: gastoAtual, limiteMensal: limiteMensal),
        ];

        // ==========================================
        // MOBILE
        // 1 gráfico por linha
        // ==========================================
        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < charts.length; i++) ...[
                charts[i],
                if (i != charts.length - 1) const SizedBox(height: 16),
              ],
            ],
          );
        }

        // ==========================================
        // DESKTOP / TABLET
        // 2 gráficos por linha
        // ==========================================
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,

            // Altura fixa evita problemas de tamanho
            // com os gráficos.
            mainAxisExtent: 325,
          ),
          itemCount: charts.length,
          itemBuilder: (context, index) {
            return charts[index];
          },
        );
      },
    );
  }
}

// ============================================================
// GRÁFICO DE GASTO MENSAL
// ============================================================

class _MonthlyExpenseChart extends StatelessWidget {
  final List<MonthlyExpense> gastos;
  final double previsao;

  const _MonthlyExpenseChart({required this.gastos, required this.previsao});

  @override
  Widget build(BuildContext context) {
    if (gastos.isEmpty) {
      return const _ChartContainer(
        title: 'Gasto mensal',
        subtitle: 'Histórico e previsão',
        child: Center(child: Text('Sem dados disponíveis')),
      );
    }

    final valores = [...gastos.map((e) => e.valor), previsao];

    final maxValue = valores.reduce((a, b) => a > b ? a : b);

    final limiteY = maxValue > 0 ? maxValue * 1.2 : 100.0;

    return _ChartContainer(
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
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),

            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),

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

                  // Meses históricos
                  if (index >= 0 && index < gastos.length) {
                    return Text(
                      gastos[index].mes,
                      style: const TextStyle(fontSize: 9),
                    );
                  }

                  // Previsão
                  if (index == gastos.length) {
                    return const Text(
                      'Prev.',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }

                  return const SizedBox();
                },
              ),
            ),
          ),

          lineBarsData: [
            // ==========================================
            // HISTÓRICO
            // ==========================================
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

            // ==========================================
            // PREVISÃO
            // ==========================================
            LineChartBarData(
              spots: [
                FlSpot((gastos.length - 1).toDouble(), gastos.last.valor),

                FlSpot(gastos.length.toDouble(), previsao),
              ],

              isCurved: true,

              barWidth: 3,

              // Linha tracejada para diferenciar
              // previsão de histórico.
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

// ============================================================
// CONSUMO POR SETOR
// ============================================================

class _SectorConsumptionChart extends StatelessWidget {
  final List<SectorConsumption> setores;

  const _SectorConsumptionChart({required this.setores});

  @override
  Widget build(BuildContext context) {
    if (setores.isEmpty) {
      return const _ChartContainer(
        title: 'Consumo por setor',
        subtitle: 'Participação no consumo total',
        child: Center(child: Text('Sem dados disponíveis')),
      );
    }

    return _ChartContainer(
      title: 'Consumo por setor',
      subtitle: 'Participação no consumo total',
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: 100,

          gridData: const FlGridData(show: true, drawVerticalLine: false),

          borderData: FlBorderData(show: false),

          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),

            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),

            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 35),
            ),

            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();

                  if (index < 0 || index >= setores.length) {
                    return const SizedBox();
                  }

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

// ============================================================
// PRINCIPAIS APARELHOS
// ============================================================

class _TopDevicesChart extends StatelessWidget {
  final List<DeviceConsumption> aparelhos;

  const _TopDevicesChart({required this.aparelhos});

  @override
  Widget build(BuildContext context) {
    if (aparelhos.isEmpty) {
      return const _ChartContainer(
        title: 'Principais aparelhos',
        subtitle: 'Participação no consumo',
        child: Center(child: Text('Sem dados disponíveis')),
      );
    }

    return _ChartContainer(
      title: 'Principais aparelhos',
      subtitle: 'Participação no consumo',
      child: Row(
        children: [
          // ==========================================
          // GRÁFICO DE PIZZA
          // ==========================================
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

          // ==========================================
          // LEGENDA
          // ==========================================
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

// ============================================================
// RESUMO FINANCEIRO
// ============================================================

class _FinancialSummary extends StatelessWidget {
  final double gastoAtual;
  final double limiteMensal;

  const _FinancialSummary({
    required this.gastoAtual,
    required this.limiteMensal,
  });

  @override
  Widget build(BuildContext context) {
    final percentual = limiteMensal > 0 ? gastoAtual / limiteMensal : 0.0;

    // Corrigido:
    // clamp retorna num, então usamos toDouble().
    final percentualExibido = (percentual * 100).clamp(0.0, 100.0).toDouble();

    return _ChartContainer(
      title: 'Resumo financeiro',
      subtitle: 'Limite mensal de custo',
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ==========================================
            // INDICADOR CIRCULAR
            // ==========================================
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: percentual.clamp(0.0, 1.0).toDouble(),

                      strokeWidth: 14,
                    ),
                  ),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${percentualExibido.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Text('utilizado', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'R\$ ${gastoAtual.toStringAsFixed(2)} '
              'de R\$ ${limiteMensal.toStringAsFixed(2)}',

              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// CONTAINER DOS GRÁFICOS
// ============================================================

class _ChartContainer extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _ChartContainer({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ==========================================
          // TÍTULO
          // ==========================================
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 3),
          // ==========================================
          // SUBTÍTULO
          // ==========================================
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 15),
          // ==========================================
          // GRÁFICO
          //
          // IMPORTANTE:
          // altura definida para evitar
          // "Cannot hit test a render box with no size"
          // ==========================================
          SizedBox(height: 220, width: double.infinity, child: child),
        ],
      ),
    );
  }
}
