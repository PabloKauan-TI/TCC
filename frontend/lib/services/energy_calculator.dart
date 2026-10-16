import '../models/consumption_models.dart';
import '../models/energy_models.dart';
import '../models/sector_model.dart';

class EnergyCalculator {
  static const List<String> _mesesPt = [
    'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
    'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'
  ];

  /// Calcula o consumo total em kWh somando todos os setores
  static double calculateTotalKwh(List<SectorConsumptionResponse> responses) {
    return responses.fold(0.0, (sum, sector) => sum + sector.consumoTotalSetor);
  }

  /// Calcula o custo financeiro em R$ com base na taxa cadastrada
  static double calculateTotalCost(double totalKwh, double taxa) {
    if (taxa <= 0) return totalKwh * 0.85; // Fallback para tarifa média padrão
    return totalKwh * taxa;
  }

  /// Calcula a distribuição percentual do consumo por setor
  static List<SectorConsumption> calculateSectorConsumptions(
    List<SectorConsumptionResponse> responses,
    List<SectorModel> allSectors,
  ) {
    final sectorNameMap = {for (var s in allSectors) s.id: s.name};
    final totalKwh = calculateTotalKwh(responses);

    if (totalKwh <= 0) {
      if (allSectors.isEmpty) return [];
      final equalShare = 100.0 / allSectors.length;
      return allSectors.map((s) => SectorConsumption(
        setor: s.name,
        porcentagem: double.parse(equalShare.toStringAsFixed(1)),
      )).toList();
    }

    return responses.map((r) {
      final nome = sectorNameMap[r.setorId] ?? 'Setor ${r.setorId}';
      final pct = (r.consumoTotalSetor / totalKwh) * 100.0;
      return SectorConsumption(
        setor: nome,
        porcentagem: double.parse(pct.toStringAsFixed(1)),
        consumoKwh: double.parse(r.consumoTotalSetor.toStringAsFixed(1)),
      );
    }).toList();
  }

  /// Agrega e seleciona os aparelhos com maior consumo em porcentagem
  static List<DeviceConsumption> calculateTopDevices(
    List<SectorConsumptionResponse> responses, {
    int maxItems = 4,
  }) {
    final Map<String, double> consumptionByDevice = {};

    for (final sector in responses) {
      for (final app in sector.aparelhos) {
        final name = app.aparelhoNome;
        consumptionByDevice[name] = (consumptionByDevice[name] ?? 0.0) + app.consumoTotal;
      }
    }

    final totalDeviceConsumption = consumptionByDevice.values.fold(0.0, (a, b) => a + b);
    if (totalDeviceConsumption <= 0) {
      return const [
        DeviceConsumption(aparelho: 'Sem leituras', porcentagem: 100.0, consumoKwh: 0.0),
      ];
    }

    final sortedEntries = consumptionByDevice.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final List<DeviceConsumption> result = [];
    double othersConsumption = 0.0;
    double othersKwh = 0.0;

    for (int i = 0; i < sortedEntries.length; i++) {
      final entry = sortedEntries[i];
      final pct = (entry.value / totalDeviceConsumption) * 100.0;

      if (i < maxItems) {
        result.add(DeviceConsumption(
          aparelho: entry.key,
          porcentagem: double.parse(pct.toStringAsFixed(1)),
          consumoKwh: double.parse(entry.value.toStringAsFixed(1)),
        ));
      } else {
        othersConsumption += pct;
        othersKwh += entry.value;
      }
    }

    if (othersConsumption > 0) {
      result.add(DeviceConsumption(
        aparelho: 'Outros',
        porcentagem: double.parse(othersConsumption.toStringAsFixed(1)),
        consumoKwh: double.parse(othersKwh.toStringAsFixed(1)),
      ));
    }

    return result;
  }

  /// Agrupa os dados temporais para a curva histórica mensal
  static List<MonthlyExpense> calculateMonthlyExpenses(
    List<SectorConsumptionResponse> responses,
    double taxa,
  ) {
    final Map<int, double> monthlyKwh = {};

    for (final sector in responses) {
      for (final app in sector.aparelhos) {
        for (final day in app.dias) {
          try {
            final date = DateTime.parse(day.data);
            final monthIndex = date.month; // 1 to 12
            monthlyKwh[monthIndex] = (monthlyKwh[monthIndex] ?? 0.0) + day.consumoTotal;
          } catch (_) {}
        }
      }
    }

    if (monthlyKwh.isEmpty) {
      final currentMonth = DateTime.now().month;
      return [
        MonthlyExpense(mes: _mesesPt[(currentMonth - 2 + 12) % 12], valor: 95.0, consumoKwh: 112.0),
        MonthlyExpense(mes: _mesesPt[(currentMonth - 1 + 12) % 12], valor: 110.0, consumoKwh: 129.5),
        MonthlyExpense(mes: _mesesPt[(currentMonth + 11) % 12], valor: 125.0, consumoKwh: 147.0),
      ];
    }

    final sortedMonths = monthlyKwh.keys.toList()..sort();
    final effectiveTaxa = taxa > 0 ? taxa : 0.85;

    return sortedMonths.map((m) {
      final nomeMes = _mesesPt[(m - 1) % 12];
      final kwh = monthlyKwh[m] ?? 0.0;
      final valor = double.parse((kwh * effectiveTaxa).toStringAsFixed(2));
      return MonthlyExpense(
        mes: nomeMes,
        valor: valor,
        consumoKwh: double.parse(kwh.toStringAsFixed(1)),
      );
    }).toList();
  }

  /// Estima o gasto do próximo mês via taxa média diária
  static double projectNextMonth({
    required double currentMonthCost,
    required int currentDay,
    required int daysInMonth,
  }) {
    if (currentDay <= 0 || currentMonthCost <= 0) return 135.0;
    final dailyRate = currentMonthCost / currentDay;
    return double.parse((dailyRate * daysInMonth).toStringAsFixed(2));
  }
}
