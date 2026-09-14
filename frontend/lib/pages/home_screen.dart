import 'package:flutter/material.dart';
import 'package:frontend/widgets/energy_summary.dart';
import 'package:frontend/widgets/energy_dashboard_charts.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // RESUMO
                EnergySummary(
                  gastoMensal: 127.08,
                  consumoKwh: 62,
                  aparelhos: 18,
                  setores: 2,
                ),

                const SizedBox(height: 24),

                // GRÁFICOS
                EnergyDashboardCharts(
                  gastosMensais: [
                    MonthlyExpense(mes: 'Mar', valor: 95),
                    MonthlyExpense(mes: 'Abr', valor: 105),
                    MonthlyExpense(mes: 'Mai', valor: 112),
                    MonthlyExpense(mes: 'Jun', valor: 108),
                    MonthlyExpense(mes: 'Jul', valor: 119),
                    MonthlyExpense(mes: 'Ago', valor: 127.08),
                  ],

                  previsaoProximoMes: 135,

                  consumoSetores: [
                    SectorConsumption(setor: 'Produção', porcentagem: 65),
                    SectorConsumption(setor: 'Administração', porcentagem: 35),
                  ],

                  principaisAparelhos: [
                    DeviceConsumption(aparelho: 'Freezer', porcentagem: 40),
                    DeviceConsumption(
                      aparelho: 'Ar-condicionado',
                      porcentagem: 30,
                    ),
                    DeviceConsumption(
                      aparelho: 'Computadores',
                      porcentagem: 20,
                    ),
                    DeviceConsumption(aparelho: 'Outros', porcentagem: 10),
                  ],

                  gastoAtual: 127.08,
                  limiteMensal: 200,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
