import 'package:flutter/material.dart';
import '../models/appliance_model.dart';
import '../models/energy_models.dart';
import '../models/sector_model.dart';
import '../models/terminal_model.dart';
import '../models/user_model.dart';
import '../services/aparelho_service.dart';
import '../services/dado_service.dart';
import '../services/energy_calculator.dart';
import '../services/prediction_service.dart';
import '../services/setor_service.dart';
import '../services/terminal_service.dart';
import '../services/user_service.dart';

class DashboardController extends ChangeNotifier {
  static final DashboardController instance = DashboardController._internal();
  factory DashboardController() => instance;

  final SetorService _setorService = SetorService();
  final AparelhoService _aparelhoService = AparelhoService();
  final TerminalService _terminalService = TerminalService();
  final UserService _userService = UserService();
  final DadoService _dadoService = DadoService();
  final PredictionService _predictionService = PredictionService();

  bool _isLoading = false;
  String? _errorMessage;

  EnergySummaryData _summary = const EnergySummaryData(
    gastoMensal: 0.0,
    consumoKwh: 0.0,
    aparelhos: 0,
    setores: 0,
  );

  List<MonthlyExpense> _gastosMensais = const [];
  double _previsaoProximoMes = 0.0;
  List<SectorConsumption> _consumoSetores = const [];
  List<DeviceConsumption> _principaisAparelhos = const [];
  double _gastoAtual = 0.0;
  final double _limiteMensal = 200.0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  EnergySummaryData get summary => _summary;
  List<MonthlyExpense> get gastosMensais => _gastosMensais;
  double get previsaoProximoMes => _previsaoProximoMes;
  List<SectorConsumption> get consumoSetores => _consumoSetores;
  List<DeviceConsumption> get principaisAparelhos => _principaisAparelhos;
  double get gastoAtual => _gastoAtual;
  double get limiteMensal => _limiteMensal;

  DashboardController._internal();

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      List<SectorModel> setores = [];
      List<ApplianceModel> aparelhos = [];
      UserModel? user;
      List<TerminalModel> terminais = [];

      try {
        setores = await _setorService.getAll();
      } catch (_) {}

      try {
        aparelhos = await _aparelhoService.getAll();
      } catch (_) {}

      try {
        user = await _userService.getUserProfile();
      } catch (_) {}

      try {
        terminais = await _terminalService.getAll();
      } catch (_) {}

      final taxa = user?.taxa ?? 0.85;
      final now = DateTime.now();
      final dataInicial = '${now.year}-${now.month.toString().padLeft(2, '0')}-01';
      final dataFinal = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      // 2. Busca telemetria real de todos os setores para o mês atual
      final sectorIds = setores.map((s) => s.id).toList();
      final consumptionResponses = await _dadoService.getConsumoTodosSetores(
        setorIds: sectorIds,
        dataInicial: dataInicial,
        dataFinal: dataFinal,
      );

      // Busca histórico semestral para compor a curva de gastos mensais
      final seisMesesAtras = DateTime(now.year, now.month - 5, 1);
      final dataInicialHistorico = '${seisMesesAtras.year}-${seisMesesAtras.month.toString().padLeft(2, '0')}-01';
      final historicoResponses = await _dadoService.getConsumoTodosSetores(
        setorIds: sectorIds,
        dataInicial: dataInicialHistorico,
        dataFinal: dataFinal,
      );

      // 3. Aplica cálculos via módulo EnergyCalculator
      final totalKwh = EnergyCalculator.calculateTotalKwh(consumptionResponses);
      final totalCost = EnergyCalculator.calculateTotalCost(totalKwh, taxa);

      _gastoAtual = totalCost;
      _summary = EnergySummaryData(
        gastoMensal: totalCost,
        consumoKwh: totalKwh,
        aparelhos: aparelhos.length,
        setores: setores.length,
      );

      _consumoSetores = EnergyCalculator.calculateSectorConsumptions(
        consumptionResponses,
        setores,
      );

      _principaisAparelhos = EnergyCalculator.calculateTopDevices(
        consumptionResponses,
      );

      _gastosMensais = EnergyCalculator.calculateMonthlyExpenses(
        historicoResponses.isNotEmpty ? historicoResponses : consumptionResponses,
        taxa,
      );

      // 4. Previsão para o próximo mês (IA ou projeção diária)
      if (terminais.isNotEmpty) {
        final pred = await _predictionService.getPrediction(
          terminalId: terminais.first.id,
        );
        if (pred != null && pred.totalPredictedValue > 0) {
          _previsaoProximoMes = double.parse(
            (pred.totalPredictedValue * taxa).toStringAsFixed(2),
          );
        } else {
          _previsaoProximoMes = EnergyCalculator.projectNextMonth(
            currentMonthCost: totalCost,
            currentDay: now.day,
            daysInMonth: 30,
          );
        }
      } else {
        _previsaoProximoMes = EnergyCalculator.projectNextMonth(
          currentMonthCost: totalCost,
          currentDay: now.day,
          daysInMonth: 30,
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
