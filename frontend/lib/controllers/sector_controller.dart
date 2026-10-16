import 'package:flutter/material.dart';
import '../models/sector_model.dart';
import '../services/setor_service.dart';

class SectorController extends ChangeNotifier {
  static final SectorController instance = SectorController._internal();
  factory SectorController() => instance;

  final SetorService _service = SetorService();

  List<SectorModel> _sectors = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SectorModel> get sectors => List.unmodifiable(_sectors);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  SectorController._internal();

  Future<void> loadSectors() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _sectors = await _service.getAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSector(String name) async {
    try {
      final newSector = await _service.create(name);
      _sectors = [..._sectors, newSector];
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSector(int id, String name) async {
    try {
      final updated = await _service.update(id, name);
      _sectors = _sectors.map((s) => s.id == id ? updated : s).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSector(int id) async {
    try {
      await _service.delete(id);
      _sectors = _sectors.where((s) => s.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
