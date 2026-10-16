import 'package:flutter/material.dart';
import '../models/energy_models.dart';
import 'dashboard/financial_summary_chart.dart';
import 'dashboard/monthly_expense_chart.dart';
import 'dashboard/sector_consumption_chart.dart';
import 'dashboard/top_devices_chart.dart';

export '../models/energy_models.dart';
export 'dashboard/chart_container.dart';
export 'dashboard/financial_summary_chart.dart';
export 'dashboard/monthly_expense_chart.dart';
export 'dashboard/sector_consumption_chart.dart';
export 'dashboard/top_devices_chart.dart';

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
          MonthlyExpenseChart(
            gastos: gastosMensais,
            previsao: previsaoProximoMes,
          ),
          SectorConsumptionChart(setores: consumoSetores),
          TopDevicesChart(aparelhos: principaisAparelhos),
          FinancialSummaryChart(
            gastoAtual: gastoAtual,
            limiteMensal: limiteMensal,
          ),
        ];

        const cardHeight = 380.0;

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < charts.length; i++) ...[
                SizedBox(height: cardHeight, child: charts[i]),
                if (i != charts.length - 1) const SizedBox(height: 16),
              ],
            ],
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: cardHeight,
          ),
          itemCount: charts.length,
          itemBuilder: (context, index) => charts[index],
        );
      },
    );
  }
}
