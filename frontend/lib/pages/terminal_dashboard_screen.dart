import 'package:flutter/material.dart';
import '../controllers/terminal_dashboard_controller.dart';
import '../models/terminal_model.dart';
import '../widgets/terminal_dashboard.dart';

class TerminalDashboardScreen extends StatelessWidget {
  final TerminalModel? terminal;
  final int? terminalId;
  final TerminalDashboardController? controller;

  const TerminalDashboardScreen({
    super.key,
    this.terminal,
    this.terminalId,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    // Permite receber o terminal via argumentos de navegação pushNamed('/terminais/dashboard', arguments: terminal)
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    TerminalModel? resolvedTerminal = terminal;
    int? resolvedTerminalId = terminalId;

    if (routeArgs is TerminalModel) {
      resolvedTerminal = routeArgs;
      resolvedTerminalId = routeArgs.id;
    } else if (routeArgs is int) {
      resolvedTerminalId = routeArgs;
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: TerminalDashboardWidget(
          terminal: resolvedTerminal,
          terminalId: resolvedTerminalId,
          controller: controller,
        ),
      ),
    );
  }
}
