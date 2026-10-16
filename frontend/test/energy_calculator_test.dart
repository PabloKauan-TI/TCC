import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/consumption_models.dart';
import 'package:frontend/models/sector_model.dart';
import 'package:frontend/services/energy_calculator.dart';

void main() {
  group('EnergyCalculator Unit Tests', () {
    test('calculateTotalKwh sums across all sectors and appliances', () {
      final responses = [
        const SectorConsumptionResponse(
          setorId: 1,
          aparelhos: [
            ApplianceConsumption(aparelhoId: 1, aparelhoNome: 'Geladeira', consumoTotal: 10.5, dias: []),
            ApplianceConsumption(aparelhoId: 2, aparelhoNome: 'Freezer', consumoTotal: 15.0, dias: []),
          ],
        ),
        const SectorConsumptionResponse(
          setorId: 2,
          aparelhos: [
            ApplianceConsumption(aparelhoId: 3, aparelhoNome: 'Computador', consumoTotal: 5.5, dias: []),
          ],
        ),
      ];

      final total = EnergyCalculator.calculateTotalKwh(responses);
      expect(total, 31.0);
    });

    test('calculateTotalCost applies user taxa correctly', () {
      final cost = EnergyCalculator.calculateTotalCost(100.0, 0.85);
      expect(cost, 85.0);
    });

    test('calculateSectorConsumptions calculates percentage shares', () {
      final responses = [
        const SectorConsumptionResponse(
          setorId: 1,
          aparelhos: [
            ApplianceConsumption(aparelhoId: 1, aparelhoNome: 'A', consumoTotal: 75.0, dias: []),
          ],
        ),
        const SectorConsumptionResponse(
          setorId: 2,
          aparelhos: [
            ApplianceConsumption(aparelhoId: 2, aparelhoNome: 'B', consumoTotal: 25.0, dias: []),
          ],
        ),
      ];

      final sectors = [
        const SectorModel(id: 1, name: 'Produção'),
        const SectorModel(id: 2, name: 'Administração'),
      ];

      final result = EnergyCalculator.calculateSectorConsumptions(responses, sectors);
      expect(result.length, 2);
      expect(result[0].setor, 'Produção');
      expect(result[0].porcentagem, 75.0);
      expect(result[1].setor, 'Administração');
      expect(result[1].porcentagem, 25.0);
    });

    test('calculateTopDevices groups and sorts appliances descending', () {
      final responses = [
        const SectorConsumptionResponse(
          setorId: 1,
          aparelhos: [
            ApplianceConsumption(aparelhoId: 1, aparelhoNome: 'Freezer', consumoTotal: 50.0, dias: []),
            ApplianceConsumption(aparelhoId: 2, aparelhoNome: 'Ar Condicionado', consumoTotal: 30.0, dias: []),
            ApplianceConsumption(aparelhoId: 3, aparelhoNome: 'PC 1', consumoTotal: 10.0, dias: []),
            ApplianceConsumption(aparelhoId: 4, aparelhoNome: 'PC 2', consumoTotal: 5.0, dias: []),
            ApplianceConsumption(aparelhoId: 5, aparelhoNome: 'Lâmpadas', consumoTotal: 5.0, dias: []),
          ],
        ),
      ];

      final result = EnergyCalculator.calculateTopDevices(responses, maxItems: 3);
      expect(result.first.aparelho, 'Freezer');
      expect(result.first.porcentagem, 50.0);
      expect(result[1].aparelho, 'Ar Condicionado');
      expect(result[1].porcentagem, 30.0);
      expect(result.last.aparelho, 'Outros');
      expect(result.last.porcentagem, 10.0);
    });

    test('projectNextMonth projects daily rate to monthly', () {
      // Gasto de R$ 50 nos primeiros 10 dias de um mês de 30 dias -> R$ 150
      final projection = EnergyCalculator.projectNextMonth(
        currentMonthCost: 50.0,
        currentDay: 10,
        daysInMonth: 30,
      );
      expect(projection, 150.0);
    });
  });
}
