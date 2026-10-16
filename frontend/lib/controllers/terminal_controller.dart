import 'package:flutter/material.dart';
import '../models/terminal_model.dart';
import '../services/terminal_service.dart';

class TerminalController extends ChangeNotifier {
  static final TerminalController instance = TerminalController._internal();
  factory TerminalController() => instance;

  final TerminalService _service = TerminalService();

  List<TerminalModel> _terminals = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TerminalModel> get terminals => List.unmodifiable(_terminals);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  TerminalController._internal();

  Future<void> loadTerminals() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _terminals = await _service.getAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTerminal({
    required String name,
    required String mac,
    required String ssid,
    required String password,
    required int aparelhoId,
    required int setorId,
  }) async {
    try {
      final newTerminal = await _service.create(
        name: name,
        mac: mac,
        ssid: ssid,
        password: password,
        aparelhoId: aparelhoId,
        setorId: setorId,
      );
      _terminals = [..._terminals, newTerminal];
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTerminal(int id, Map<String, dynamic> data) async {
    try {
      final updated = await _service.update(id, data);
      _terminals = _terminals.map((t) => t.id == id ? updated : t).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTerminal(int id) async {
    try {
      await _service.delete(id);
      _terminals = _terminals.where((t) => t.id != id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
