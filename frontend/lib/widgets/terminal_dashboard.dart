import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/terminal_dashboard_controller.dart';
import '../models/terminal_model.dart';
import 'terminal_dashboard/terminal_kpi_card.dart';
import 'terminal_dashboard/terminal_power_chart.dart';
import 'terminal_dashboard/terminal_power_factor_chart.dart';
import 'terminal_dashboard/terminal_readings_table.dart';
import 'terminal_dashboard/terminal_voltage_current_chart.dart';

class TerminalDashboardWidget extends StatefulWidget {
  final TerminalModel? terminal;
  final int? terminalId;
  final TerminalDashboardController? controller;

  const TerminalDashboardWidget({
    super.key,
    this.terminal,
    this.terminalId,
    this.controller,
  });

  @override
  State<TerminalDashboardWidget> createState() =>
      _TerminalDashboardWidgetState();
}

class _TerminalDashboardWidgetState extends State<TerminalDashboardWidget> {
  late final TerminalDashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TerminalDashboardController();

    if (widget.controller == null) {
      final id = widget.terminal?.id ?? widget.terminalId ?? 1;
      _controller.loadData(id, terminal: widget.terminal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final primaryColor = scheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    final user = AuthController.instance.currentUser;
    final taxa = user?.taxa ?? 0.85;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.isLoading && _controller.readings.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 64.0),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final terminal = _controller.terminal ?? widget.terminal;
        final terminalName = terminal?.name ?? 'Terminal #${widget.terminalId ?? ""}';
        final terminalMac = terminal?.mac ?? 'MAC Desconhecido';
        final terminalWifi = terminal?.ssid ?? 'N/A';
        final aparelhoNome = terminal?.aparelhoName ?? 'Aparelho vinculado';
        final setorNome = terminal?.setorName ?? 'Setor';

        final activePower = _controller.activePowerNow;
        final voltage = _controller.voltageNow;
        final current = _controller.currentNow;
        final energy = _controller.energyTotal;
        final frequency = _controller.frequencyNow;
        final pf = _controller.pfNow;
        final cost = _controller.calculateCost(taxa);

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header do Terminal (Breadcrumb, Nome, MAC e Ações)
              _buildHeader(
                context,
                terminalName: terminalName,
                terminalMac: terminalMac,
                terminalWifi: terminalWifi,
                aparelhoNome: aparelhoNome,
                setorNome: setorNome,
                scheme: scheme,
                primaryColor: primaryColor,
                isDark: isDark,
              ),
              const SizedBox(height: 18),

              // Banner informativo se estiver utilizando telemetria de demonstração
              if (_controller.isUsingDemoData) ...[
                _buildDemoBanner(context, scheme, primaryColor),
                const SizedBox(height: 18),
              ],

              // 2. Grade de Cartões de Métricas Instantâneas (KPIs)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 850;
                  final isMedium = constraints.maxWidth > 550;
                  final crossAxisCount = isWide ? 4 : (isMedium ? 2 : 1);

                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: isWide ? 1.45 : (isMedium ? 1.7 : 2.0),
                    children: [
                      TerminalKpiCard(
                        title: 'Potência Ativa',
                        value: activePower.toStringAsFixed(1),
                        unit: 'W',
                        icon: Icons.bolt,
                        color: AppTheme.accentGreen,
                        subtitle: 'Pico: ${_controller.maxPower.toStringAsFixed(1)} W',
                        badge: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: activePower > 10 ? Colors.green.withValues(alpha: 0.15) : Colors.grey.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            activePower > 10 ? 'EM CARGA' : 'STANDBY',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: activePower > 10 ? Colors.green : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      TerminalKpiCard(
                        title: 'Tensão & Corrente',
                        value: '${voltage.toStringAsFixed(1)} V',
                        unit: '',
                        icon: Icons.electric_meter_outlined,
                        color: AppTheme.chartBlue,
                        subtitle: 'Corrente: ${current.toStringAsFixed(2)} A',
                        badge: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.chartBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'REDE AC',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.chartBlue,
                            ),
                          ),
                        ),
                      ),
                      TerminalKpiCard(
                        title: 'Consumo & Custo',
                        value: energy.toStringAsFixed(2),
                        unit: 'kWh',
                        icon: Icons.monetization_on_outlined,
                        color: AppTheme.chartAmber,
                        subtitle: 'Custo est.: R\$ ${cost.toStringAsFixed(2)}',
                        badge: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.chartAmber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'R\$ ${taxa.toStringAsFixed(2)}/kWh',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.chartAmber,
                            ),
                          ),
                        ),
                      ),
                      TerminalKpiCard(
                        title: 'Fator Potência & Freq',
                        value: pf.toStringAsFixed(2),
                        unit: 'FP',
                        icon: Icons.speed,
                        color: _controller.isPfCompliant ? AppTheme.chartTeal : Colors.orangeAccent,
                        subtitle: 'Frequência: ${frequency.toStringAsFixed(1)} Hz',
                        badge: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: (_controller.isPfCompliant ? Colors.green : Colors.orangeAccent)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _controller.isPfCompliant ? '≥ 0.92 OK' : '< 0.92 ALERTA',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: _controller.isPfCompliant ? Colors.green : Colors.orangeAccent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // 3. Previsão de ML se disponível
              if (_controller.prediction != null) ...[
                _buildPredictionCard(context, _controller.prediction!, taxa, scheme, primaryColor),
                const SizedBox(height: 20),
              ],

              // 4. Gráficos de Análise das Métricas
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 900;

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 340,
                            child: TerminalPowerChart(
                              readings: _controller.chronologicalReadings,
                              averagePower: _controller.averagePower,
                              maxPower: _controller.maxPower,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SizedBox(
                            height: 340,
                            child: TerminalVoltageCurrentChart(
                              readings: _controller.chronologicalReadings,
                            ),
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        SizedBox(
                          height: 320,
                          child: TerminalPowerChart(
                            readings: _controller.chronologicalReadings,
                            averagePower: _controller.averagePower,
                            maxPower: _controller.maxPower,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 320,
                          child: TerminalVoltageCurrentChart(
                            readings: _controller.chronologicalReadings,
                          ),
                        ),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 16),

              // Gráfico de Fator de Potência
              SizedBox(
                height: 310,
                child: TerminalPowerFactorChart(
                  readings: _controller.chronologicalReadings,
                  averagePf: _controller.averagePf,
                  isPfCompliant: _controller.isPfCompliant,
                ),
              ),
              const SizedBox(height: 20),

              // 5. Tabela Detalhada com cada Medição do Terminal
              TerminalReadingsTable(readings: _controller.readings),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    required String terminalName,
    required String terminalMac,
    required String terminalWifi,
    required String aparelhoNome,
    required String setorNome,
    required ColorScheme scheme,
    required Color primaryColor,
    required bool isDark,
  }) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [
              primaryColor.withValues(alpha: 0.12),
              scheme.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Botão Voltar
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => Navigator.pop(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 2.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back, size: 16, color: primaryColor),
                    const SizedBox(width: 6),
                    Text(
                      'Voltar para Terminais',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Linha Principal do Terminal
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: primaryColor.withValues(alpha: 0.2),
                  child: Icon(Icons.devices, color: primaryColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              terminalName,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(backgroundColor: Colors.green, radius: 3),
                                SizedBox(width: 5),
                                Text(
                                  'Conectado',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _buildInfoBadge(Icons.memory, 'MAC: $terminalMac', scheme),
                          _buildInfoBadge(Icons.wifi, 'SSID: $terminalWifi', scheme),
                          _buildInfoBadge(Icons.electrical_services, aparelhoNome, scheme),
                          _buildInfoBadge(Icons.business, setorNome, scheme),
                        ],
                      ),
                    ],
                  ),
                ),

                // Botão Recarregar
                IconButton(
                  tooltip: 'Recarregar leituras',
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    final id = widget.terminal?.id ?? widget.terminalId ?? 1;
                    _controller.loadData(id, terminal: widget.terminal);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String text, ColorScheme scheme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: scheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: scheme.onSurfaceVariant,
            fontFamily: icon == Icons.memory ? 'monospace' : null,
          ),
        ),
      ],
    );
  }

  Widget _buildDemoBanner(BuildContext context, ColorScheme scheme, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: primaryColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Aguardando primeiras transmissões MQTT deste terminal. Exibindo telemetria amostral contínua para simulação.',
              style: TextStyle(fontSize: 12.5, color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionCard(
    BuildContext context,
    dynamic prediction,
    double taxa,
    ColorScheme scheme,
    Color primaryColor,
  ) {
    final totalPredicted = prediction.totalPredictedValue as double;
    final cost = totalPredicted * taxa;

    return Card(
      elevation: 0,
      color: primaryColor.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.auto_awesome, color: primaryColor, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Previsão de Consumo por Inteligência Artificial (Próximos 30 dias)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Projeção baseada nos modelos estatísticos AutoETS/ARIMA treinados com o histórico deste terminal.',
                    style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${totalPredicted.toStringAsFixed(1)} kWh',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                Text(
                  'R\$ ${cost.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
