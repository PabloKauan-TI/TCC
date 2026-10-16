import 'package:flutter/material.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/energy_dashboard_charts.dart';
import '../widgets/energy_summary.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DashboardController _controller = DashboardController.instance;

  @override
  void initState() {
    super.initState();
    _controller.loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: _controller.loadDashboard,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // RESUMO DE ENERGIA (DADOS DINÂMICOS DA API)
                      EnergySummary(
                        gastoMensal: _controller.summary.gastoMensal,
                        consumoKwh: _controller.summary.consumoKwh,
                        aparelhos: _controller.summary.aparelhos,
                        setores: _controller.summary.setores,
                      ),

                      const SizedBox(height: 24),

                      // GRÁFICOS DO DASHBOARD
                      EnergyDashboardCharts(
                        gastosMensais: _controller.gastosMensais,
                        previsaoProximoMes: _controller.previsaoProximoMes,
                        consumoSetores: _controller.consumoSetores,
                        principaisAparelhos: _controller.principaisAparelhos,
                        gastoAtual: _controller.gastoAtual,
                        limiteMensal: _controller.limiteMensal,
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
