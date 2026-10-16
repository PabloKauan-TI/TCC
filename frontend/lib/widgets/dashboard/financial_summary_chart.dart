import 'package:flutter/material.dart';
import '../../app_theme.dart';
import 'chart_container.dart';

class FinancialSummaryChart extends StatelessWidget {
  final double gastoAtual;
  final double limiteMensal;

  const FinancialSummaryChart({
    super.key,
    required this.gastoAtual,
    required this.limiteMensal,
  });

  static const List<String> _meses = [
    'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
    'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final percentual = limiteMensal > 0 ? gastoAtual / limiteMensal : 0.0;
    final percentualExibido = (percentual * 100).clamp(0.0, 100.0).toDouble();
    final dentroDaMeta = percentual <= 0.95;

    final saldoRestante = (limiteMensal - gastoAtual).clamp(0.0, double.infinity);
    final margem = limiteMensal > 0
        ? ((limiteMensal - gastoAtual) / limiteMensal * 100).clamp(0.0, 100.0)
        : 0.0;

    final now = DateTime.now();
    final diasNoMes = DateTime(now.year, now.month + 1, 0).day;
    final diaAtual = now.day;

    final projecaoFechamento = diaAtual > 0
        ? (gastoAtual / diaAtual) * diasNoMes
        : gastoAtual;
    final diffTeto = limiteMensal - projecaoFechamento;

    return ChartContainer(
      title: 'Teto Orçamentário',
      subtitle:
          'Execução financeira sobre a meta aprovada de ${_meses[now.month - 1]}',
      dotColor: AppTheme.accentGreen,
      headerAction: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: dentroDaMeta
              ? AppTheme.accentGreen.withValues(alpha: 0.12)
              : const Color(0xFFE57373).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: dentroDaMeta
                ? AppTheme.accentGreen.withValues(alpha: 0.3)
                : const Color(0xFFE57373).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              dentroDaMeta
                  ? Icons.check_circle_outline
                  : Icons.warning_amber_rounded,
              size: 13,
              color: dentroDaMeta
                  ? AppTheme.accentGreen
                  : const Color(0xFFE57373),
            ),
            const SizedBox(width: 4),
            Text(
              dentroDaMeta ? 'Dentro da Meta' : 'Atenção ao Teto',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: dentroDaMeta
                    ? AppTheme.accentGreen
                    : const Color(0xFFE57373),
              ),
            ),
          ],
        ),
      ),
      child: Row(
        children: [
          // Medidor Circular (Gauge)
          Expanded(
            flex: 9,
            child: Center(
              child: SizedBox(
                width: 130,
                height: 130,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 125,
                      height: 125,
                      child: CircularProgressIndicator(
                        value: percentual.clamp(0.0, 1.0).toDouble(),
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        color: dentroDaMeta
                            ? AppTheme.accentGreen
                            : const Color(0xFFE57373),
                        backgroundColor: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.black.withValues(alpha: 0.05),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${percentualExibido.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          'CONSUMIDO',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$diaAtual de $diasNoMes dias',
                          style: TextStyle(
                            fontSize: 9.5,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Blocos de métricas à direita
          Expanded(
            flex: 12,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // 1. TETO MENSAL HOMOLOGADO
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TETO MENSAL HOMOLOGADO',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'R\$ ${_formatarMoeda(limiteMensal)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.black.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.account_balance,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                // 2. SALDO RESTANTE DISPONÍVEL
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SALDO RESTANTE DISPONÍVEL',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'R\$ ${_formatarMoeda(saldoRestante)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accentGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${margem.toStringAsFixed(0)}% Margem',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.accentGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                // 3. PROJEÇÃO DE FECHAMENTO
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PROJEÇÃO DE FECHAMENTO',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'R\$ ${_formatarMoeda(projecaoFechamento)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: diffTeto >= 0
                            ? AppTheme.accentGreen.withValues(alpha: 0.12)
                            : const Color(0xFFE57373).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            diffTeto >= 0
                                ? '(-R\$ ${_formatarMoeda(diffTeto)} sob teto)'
                                : '(+R\$ ${_formatarMoeda(diffTeto.abs())} acima)',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              color: diffTeto >= 0
                                  ? AppTheme.accentGreen
                                  : const Color(0xFFE57373),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            diffTeto >= 0
                                ? Icons.trending_down
                                : Icons.trending_up,
                            size: 11,
                            color: diffTeto >= 0
                                ? AppTheme.accentGreen
                                : const Color(0xFFE57373),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatarMoeda(double valor) {
    return valor.toStringAsFixed(2).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}
