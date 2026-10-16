import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/widgets/energy_dashboard_charts.dart';

void main() {
  group('Dashboard Charts Redesign Tests', () {
    testWidgets('MonthlyExpenseChart renders title, KPIs, legends and footer', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 600));

      final gastos = [
        const MonthlyExpense(mes: 'Jun', valor: 28000),
        const MonthlyExpense(mes: 'Jul', valor: 31000),
        const MonthlyExpense(mes: 'Ago', valor: 29000),
        const MonthlyExpense(mes: 'Nov', valor: 48650),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 400,
              child: MonthlyExpenseChart(
                gastos: gastos,
                previsao: 46200,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Gasto Mensal e Previsão'), findsOneWidget);
      expect(find.text('Realizado'), findsOneWidget);
      expect(find.text('Previsão'), findsOneWidget);
      expect(find.text('MÊS ATUAL (NOV)'), findsOneWidget);
      expect(find.text('Meta Corporativa Conforme'), findsOneWidget);
    });

    testWidgets('SectorConsumptionChart renders horizontal breakdown and badge', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 600));

      final setores = [
        const SectorConsumption(setor: 'Produção', porcentagem: 42, consumoKwh: 20433),
        const SectorConsumption(setor: 'Data Center', porcentagem: 24, consumoKwh: 11676),
        const SectorConsumption(setor: 'Climatização', porcentagem: 18, consumoKwh: 8757),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 400,
              child: SectorConsumptionChart(setores: setores),
            ),
          ),
        ),
      );

      expect(find.text('Consumo por Setor'), findsOneWidget);
      expect(find.text('3 Setores'), findsOneWidget);
      expect(find.text('Produção'), findsOneWidget);
      expect(find.text('42%'), findsOneWidget);
      expect(find.text('Detalhar Setores →'), findsOneWidget);
    });

    testWidgets('TopDevicesChart renders donut center and device list', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 600));

      final aparelhos = [
        const DeviceConsumption(aparelho: 'Chiller 01', porcentagem: 35, consumoKwh: 17027),
        const DeviceConsumption(aparelho: 'Compressores', porcentagem: 28, consumoKwh: 13622),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 400,
              child: TopDevicesChart(aparelhos: aparelhos),
            ),
          ),
        ),
      );

      expect(find.text('Top 5 Aparelhos Críticos'), findsOneWidget);
      expect(find.text('TOP 1'), findsOneWidget);
      expect(find.text('35%'), findsWidgets);
      expect(find.text('Inventário Completo →'), findsOneWidget);
    });

    testWidgets('FinancialSummaryChart renders budget ceiling, margin and metrics', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 600));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 400,
              child: FinancialSummaryChart(
                gastoAtual: 38920,
                limiteMensal: 50000,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Teto Orçamentário'), findsOneWidget);
      expect(find.text('CONSUMIDO'), findsOneWidget);
      expect(find.text('TETO MENSAL HOMOLOGADO'), findsOneWidget);
      expect(find.text('SALDO RESTANTE DISPONÍVEL'), findsOneWidget);
      expect(find.text('PROJEÇÃO DE FECHAMENTO'), findsOneWidget);
      expect(find.text('Histórico Contábil →'), findsOneWidget);
    });

    testWidgets('EnergyDashboardCharts renders all 4 charts in grid', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: EnergyDashboardCharts(
                gastosMensais: [
                  MonthlyExpense(mes: 'Nov', valor: 25000),
                ],
                previsaoProximoMes: 24000,
                consumoSetores: [
                  SectorConsumption(setor: 'TI', porcentagem: 100),
                ],
                principaisAparelhos: [
                  DeviceConsumption(aparelho: 'Servidor', porcentagem: 100),
                ],
                gastoAtual: 25000,
                limiteMensal: 30000,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Gasto Mensal e Previsão'), findsOneWidget);
      expect(find.text('Consumo por Setor'), findsOneWidget);
      expect(find.text('Top 5 Aparelhos Críticos'), findsOneWidget);
      expect(find.text('Teto Orçamentário'), findsOneWidget);
    });
  });
}
