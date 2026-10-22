import 'dart:math';
import 'package:flutter/material.dart';
import '../models/prediction_model.dart';
import '../models/terminal_model.dart';
import '../models/terminal_reading_model.dart';
import '../services/prediction_service.dart';
import '../services/terminal_service.dart';

class TerminalDashboardController extends ChangeNotifier {
  final TerminalService _terminalService = TerminalService();
  final PredictionService _predictionService = PredictionService();

  TerminalModel? _terminal;
  List<TerminalReadingModel> _readings = [];
  PredictionResponse? _prediction;

  bool _isLoading = false;
  String? _errorMessage;
  bool _isUsingDemoData = false;

  TerminalModel? get terminal => _terminal;
  List<TerminalReadingModel> get readings => List.unmodifiable(_readings);
  PredictionResponse? get prediction => _prediction;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isUsingDemoData => _isUsingDemoData;

  /// Leituras ordenadas cronologicamente (da mais antiga para a mais recente), ideais para gráficos
  List<TerminalReadingModel> get chronologicalReadings {
    final list = List<TerminalReadingModel>.from(_readings);
    list.sort((a, b) => a.data.compareTo(b.data));
    return list;
  }

  /// Leituras da mais recente para a mais antiga, ideais para listagem em tabela
  List<TerminalReadingModel> get recentReadings {
    final list = List<TerminalReadingModel>.from(_readings);
    list.sort((a, b) => b.data.compareTo(a.data));
    return list;
  }

  TerminalReadingModel? get latestReading {
    if (_readings.isEmpty) return null;
    return recentReadings.first;
  }

  double get activePowerNow => latestReading?.power ?? 0.0;
  double get voltageNow => latestReading?.voltage ?? 0.0;
  double get currentNow => latestReading?.current ?? 0.0;
  double get energyTotal => latestReading?.energy ?? 0.0;
  double get frequencyNow => latestReading?.frequency ?? 60.0;
  double get pfNow => latestReading?.pf ?? 1.0;

  double get averagePower {
    if (_readings.isEmpty) return 0.0;
    final sum = _readings.fold(0.0, (acc, r) => acc + r.power);
    return sum / _readings.length;
  }

  double get maxPower {
    if (_readings.isEmpty) return 0.0;
    return _readings.map((r) => r.power).reduce(max);
  }

  double get minVoltage {
    if (_readings.isEmpty) return 0.0;
    return _readings.map((r) => r.voltage).reduce(min);
  }

  double get maxVoltage {
    if (_readings.isEmpty) return 0.0;
    return _readings.map((r) => r.voltage).reduce(max);
  }

  double get averageVoltage {
    if (_readings.isEmpty) return 0.0;
    final sum = _readings.fold(0.0, (acc, r) => acc + r.voltage);
    return sum / _readings.length;
  }

  double get averagePf {
    if (_readings.isEmpty) return 1.0;
    final sum = _readings.fold(0.0, (acc, r) => acc + r.pf);
    return sum / _readings.length;
  }

  /// Padrão ANEEL de conformidade do Fator de Potência: >= 0.92
  bool get isPfCompliant => (latestReading?.pf ?? 1.0) >= 0.92;

  /// Conformidade de frequência: nominal 60Hz ± 0.5Hz
  bool get isFrequencyNormal {
    final freq = latestReading?.frequency ?? 60.0;
    return freq >= 59.5 && freq <= 60.5;
  }

  double calculateCost(double taxa) {
    final effTaxa = taxa > 0 ? taxa : 0.85;
    return energyTotal * effTaxa;
  }

  void setTerminal(TerminalModel terminal) {
    _terminal = terminal;
    notifyListeners();
  }

  void initWithDemo(TerminalModel terminal) {
    _terminal = terminal;
    _readings = _generateDemoReadings(terminal.id);
    _isUsingDemoData = true;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadData(int terminalId, {TerminalModel? terminal}) async {
    _isLoading = true;
    _errorMessage = null;
    if (terminal != null) {
      _terminal = terminal;
    }
    notifyListeners();

    try {
      if (_terminal == null) {
        try {
          _terminal = await _terminalService.getById(terminalId);
        } catch (_) {}
      }

      // 1. Busca leituras reais de telemetria do terminal
      final fetchedReadings = await _terminalService.getReadings(terminalId);

      if (fetchedReadings.isNotEmpty) {
        _readings = fetchedReadings;
        _isUsingDemoData = false;
      } else {
        // Se ainda não houver telemetria registrada, gera conjunto realista de demonstração
        _readings = _generateDemoReadings(terminalId);
        _isUsingDemoData = true;
      }

      // 2. Busca previsão de Machine Learning do terminal (se disponível)
      try {
        _prediction = await _predictionService.getPrediction(terminalId: terminalId);
      } catch (_) {
        _prediction = null;
      }
    } catch (e) {
      _errorMessage = e.toString();
      if (_readings.isEmpty) {
        _readings = _generateDemoReadings(terminalId);
        _isUsingDemoData = true;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleDemoData() {
    final termId = _terminal?.id ?? 1;
    if (_isUsingDemoData) {
      _readings = [];
      _isUsingDemoData = false;
    } else {
      _readings = _generateDemoReadings(termId);
      _isUsingDemoData = true;
    }
    notifyListeners();
  }

  /// Gera leituras representativas das últimas 24 horas caso o terminal seja recém-criado
  List<TerminalReadingModel> _generateDemoReadings(int terminalId) {
    final now = DateTime.now();
    final List<TerminalReadingModel> list = [];
    double accumulatedEnergy = 14.2;

    for (int i = 24; i >= 0; i--) {
      final time = now.subtract(Duration(hours: i));
      final hour = time.hour;

      // Padrão de curva de carga realista (pico das 11h-14h e 18h-21h)
      double basePower = 350.0;
      if (hour >= 8 && hour <= 18) {
        basePower = 780.0 + (sin(hour) * 120.0);
      } else if (hour >= 19 && hour <= 23) {
        basePower = 520.0 + (cos(hour) * 80.0);
      } else {
        basePower = 110.0 + (sin(hour) * 30.0);
      }

      final randomJitter = (Random(i * 17).nextDouble() - 0.5) * 40.0;
      final power = max(50.0, basePower + randomJitter);

      final voltageJitter = (Random(i * 31).nextDouble() - 0.5) * 6.0;
      final voltage = 220.0 + voltageJitter;

      final current = power / (voltage * 0.94);
      final frequency = 60.0 + ((Random(i * 47).nextDouble() - 0.5) * 0.2);
      final pf = 0.93 + ((Random(i * 73).nextDouble() - 0.5) * 0.05);

      accumulatedEnergy += (power / 1000.0);

      list.add(
        TerminalReadingModel(
          id: 1000 + i,
          terminalId: terminalId,
          data: time,
          power: double.parse(power.toStringAsFixed(2)),
          voltage: double.parse(voltage.toStringAsFixed(1)),
          current: double.parse(current.toStringAsFixed(3)),
          energy: double.parse(accumulatedEnergy.toStringAsFixed(3)),
          frequency: double.parse(frequency.toStringAsFixed(2)),
          pf: double.parse(pf.clamp(0.85, 0.99).toStringAsFixed(2)),
        ),
      );
    }

    return list;
  }
}
