import 'package:flutter/material.dart';
import 'chart_container.dart';

class FinancialSummaryChart extends StatelessWidget {
  final double gastoAtual;
  final double limiteMensal;

  const FinancialSummaryChart({
    super.key,
    required this.gastoAtual,
    required this.limiteMensal,
  });

  @override
  Widget build(BuildContext context) {
    final percentual = limiteMensal > 0 ? gastoAtual / limiteMensal : 0.0;
    final percentualExibido = (percentual * 100).clamp(0.0, 100.0).toDouble();

    return ChartContainer(
      title: 'Resumo financeiro',
      subtitle: 'Limite mensal de custo',
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 140,
              height: 140,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: CircularProgressIndicator(
                      value: percentual.clamp(0.0, 1.0).toDouble(),
                      strokeWidth: 12,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${percentualExibido.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('utilizado', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'R\$ ${gastoAtual.toStringAsFixed(2)} de R\$ ${limiteMensal.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
