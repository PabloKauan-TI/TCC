import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/appliance_model.dart';
import 'package:frontend/models/energy_models.dart';
import 'package:frontend/models/sector_model.dart';
import 'package:frontend/models/terminal_model.dart';
import 'package:frontend/models/user_model.dart';

void main() {
  group('Models Serialization Tests', () {
    test('SectorModel parsing and toJson', () {
      final json = {'id': 1, 'name': 'Laboratório de Elétrica'};
      final sector = SectorModel.fromJson(json);

      expect(sector.id, 1);
      expect(sector.name, 'Laboratório de Elétrica');
      expect(sector.toJson(), json);
    });

    test('ApplianceModel parsing with both numeric and string values', () {
      final json = {
        'id': 10,
        'name': 'Ar Condicionado',
        'power': '1500.5',
        'voltage': '220',
        'marca': 'Daikin',
        'setor_id': 2,
      };
      final appliance = ApplianceModel.fromJson(json);

      expect(appliance.id, 10);
      expect(appliance.name, 'Ar Condicionado');
      expect(appliance.power, 1500.5);
      expect(appliance.voltage, 220.0);
      expect(appliance.marca, 'Daikin');
      expect(appliance.setorId, 2);
    });

    test('ApplianceModel parsing with manufacturer fallback', () {
      final json = {
        'id': 11,
        'name': 'Freezer',
        'power': 300,
        'voltage': 127,
        'manufacturer': 'Consul',
      };
      final appliance = ApplianceModel.fromJson(json);

      expect(appliance.marca, 'Consul');
    });

    test('TerminalModel parsing', () {
      final json = {
        'id': 5,
        'name': 'Terminal ESP32',
        'mac': 'AA:BB:CC:DD:EE:FF',
        'ssid': 'Laboratorio_WiFi',
        'password': 'secretPassword',
        'aparelho_id': 10,
        'setor_id': 1,
      };
      final terminal = TerminalModel.fromJson(json);

      expect(terminal.id, 5);
      expect(terminal.name, 'Terminal ESP32');
      expect(terminal.mac, 'AA:BB:CC:DD:EE:FF');
      expect(terminal.ssid, 'Laboratorio_WiFi');
      expect(terminal.password, 'secretPassword');
      expect(terminal.aparelhoId, 10);
      expect(terminal.setorId, 1);
    });

    test('UserModel parsing and numeric taxa conversion', () {
      final json = {
        'id': 1,
        'name': 'Pablo Kauan',
        'email': 'pablo@example.com',
        'taxa': '0.85',
      };
      final user = UserModel.fromJson(json);

      expect(user.id, 1);
      expect(user.name, 'Pablo Kauan');
      expect(user.email, 'pablo@example.com');
      expect(user.taxa, 0.85);
      expect(user.initials, 'PK');
      expect(user.formattedTaxa, 'R\$ 0.85/kWh');

      final copied = user.copyWith(taxa: 1.25);
      expect(copied.taxa, 1.25);
      expect(copied.name, 'Pablo Kauan');
    });

    test('EnergyModels parsing', () {
      final expense = MonthlyExpense.fromJson({'mes': 'Jan', 'valor': 150.0});
      expect(expense.mes, 'Jan');
      expect(expense.valor, 150.0);

      final sectorConsumption = SectorConsumption.fromJson({'setor': 'Admin', 'porcentagem': 45.5});
      expect(sectorConsumption.setor, 'Admin');
      expect(sectorConsumption.porcentagem, 45.5);
    });
  });
}
