import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/energy_models.dart';
import 'chart_container.dart';

class SectorConsumptionChart extends StatelessWidget {
  final List<SectorConsumption> setores;

  const SectorConsumptionChart({super.key, required this.setores});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (setores.isEmpty) {
      return ChartContainer(
        title: 'Consumo por Setor',
        subtitle: 'Distribuição da carga ativa nas unidades da planta',
        dotColor: AppTheme.secondaryColor,
        child: const Center(child: Text('Nenhum setor cadastrado')),
      );
    }

    final topSetores = setores.take(5).toList();

    return ChartContainer(
      title: 'Consumo por Setor',
      subtitle: 'Distribuição da carga ativa nas unidades da planta',
      dotColor: AppTheme.secondaryColor,
      headerAction: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
          ),
        ),
        child: Text(
          '${setores.length} Setores',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (int i = 0; i < topSetores.length; i++)
            _buildSectorRow(
              item: topSetores[i],
              color: AppTheme.chartPalette[i % AppTheme.chartPalette.length],
              theme: theme,
              isDark: isDark,
            ),
        ],
      ),
    );
  }

  Widget _buildSectorRow({
    required SectorConsumption item,
    required Color color,
    required ThemeData theme,
    required bool isDark,
  }) {
    final pct = item.porcentagem;
    final widthFactor = (pct / 100.0).clamp(0.03, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      item.setor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  if (item.subtitulo != null && item.subtitulo!.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Text(
                      '(${item.subtitulo})',
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (item.consumoKwh != null && item.consumoKwh! > 0) ...[
              Text(
                '${_formatarNumero(item.consumoKwh!)} kWh',
                style: TextStyle(
                  fontSize: 11,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              '${pct.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        // Barra de progresso arredondada
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Container(
            height: 6,
            width: double.infinity,
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.05),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: widthFactor,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _formatarNumero(double valor) {
    if (valor >= 1000) {
      return valor.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]}.',
          );
    }
    return valor.toStringAsFixed(1);
  }
}
