import 'package:flutter/material.dart';
import '../models/appliance_model.dart';
import '../services/aparelho_service.dart';

class ApplianceController extends ChangeNotifier {
  static final ApplianceController instance = ApplianceController._internal();
  factory ApplianceController() => instance;

  final AparelhoService _service = AparelhoService();

  List<ApplianceModel> _appliances = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ApplianceModel> get appliances => List.unmodifiable(_appliances);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ApplianceController._internal();

  Future<void> loadAppliances() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _appliances = await _service.getAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAppliance({
    required String name,
    required double power,
    required double voltage,
    required String marca,
    required int setorId,
  }) async {
    try {
      final newAppliance = await _service.create(
        name: name,
        power: power,
        voltage: voltage,
        marca: marca,
        setorId: setorId,
      );
      _appliances = [..._appliances, newAppliance];
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAppliance(int id, Map<String, dynamic> data) async {
    try {
      final updated = await _service.update(id, data);
      _appliances = _appliances.map((a) => a.id == id ? updated : a).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAppliance(int id) async {
    try {
      await _service.delete(id);
      _appliances = _appliances.where((a) => a.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
