import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/controllers/terminal_dashboard_controller.dart';
import 'package:frontend/models/terminal_model.dart';
import 'package:frontend/pages/terminal_dashboard_screen.dart';
import 'package:frontend/widgets/terminal_dashboard/terminal_kpi_card.dart';
import 'package:frontend/widgets/terminal_dashboard/terminal_power_chart.dart';
import 'package:frontend/widgets/terminal_dashboard/terminal_power_factor_chart.dart';
import 'package:frontend/widgets/terminal_dashboard/terminal_readings_table.dart';
import 'package:frontend/widgets/terminal_dashboard/terminal_voltage_current_chart.dart';

void main() {
  const mockTerminal = TerminalModel(
    id: 1,
    name: 'Terminal Laboratório 01',
    mac: 'AA:BB:CC:DD:EE:01',
    ssid: 'WiFi_Engenharia',
    aparelhoId: 2,
    setorId: 1,
    aparelhoName: 'Ar Condicionado Central',
    setorName: 'Laboratório de Elétrica',
  );

  testWidgets('TerminalDashboardScreen renders header, KPIs, charts and table', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = TerminalDashboardController()..initWithDemo(mockTerminal);

    await tester.pumpWidget(
      MaterialApp(
        home: TerminalDashboardScreen(
          terminal: mockTerminal,
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Header do Terminal
    expect(find.text('Terminal Laboratório 01'), findsOneWidget);
    expect(find.text('MAC: AA:BB:CC:DD:EE:01'), findsOneWidget);
    expect(find.text('SSID: WiFi_Engenharia'), findsOneWidget);
    expect(find.text('Ar Condicionado Central'), findsOneWidget);
    expect(find.text('Laboratório de Elétrica'), findsOneWidget);
    expect(find.text('Voltar para Terminais'), findsOneWidget);

    // 2. Cartões de Métricas (KPIs)
    expect(find.byType(TerminalKpiCard), findsNWidgets(4));
    expect(find.text('Potência Ativa'), findsOneWidget);
    expect(find.text('Tensão & Corrente'), findsOneWidget);
    expect(find.text('Consumo & Custo'), findsOneWidget);
    expect(find.text('Fator Potência & Freq'), findsOneWidget);

    // 3. Gráficos de Análise
    expect(find.byType(TerminalPowerChart), findsOneWidget);
    expect(find.byType(TerminalVoltageCurrentChart), findsOneWidget);
    expect(find.byType(TerminalPowerFactorChart), findsOneWidget);

    // 4. Tabela de Detalhamento das Leituras
    expect(find.byType(TerminalReadingsTable), findsOneWidget);
    expect(find.text('Detalhamento das Leituras'), findsOneWidget);
    expect(find.text('Potência (W)'), findsOneWidget);
    expect(find.text('Tensão (V)'), findsNWidgets(2));
    expect(find.text('Corrente (A)'), findsNWidgets(2));
    expect(find.text('Energia (kWh)'), findsOneWidget);
  });
}
