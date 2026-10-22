import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import 'auth_controller.dart';
import 'dashboard_controller.dart';

class ProfileController extends ChangeNotifier {
  static final ProfileController instance = ProfileController._internal();
  factory ProfileController() => instance;

  final UserService _userService = UserService();

  UserModel? _profile;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  ProfileController._internal();

  UserModel? get profile => _profile ?? AuthController.instance.currentUser;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> loadProfile({bool forceRefresh = false}) async {
    if (!forceRefresh && _profile != null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _userService.getUserProfile();
      _profile = user;
      AuthController.instance.setCurrentUser(user);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? email,
    String? password,
    double? taxa,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final oldTaxa = _profile?.taxa;
      final updatedUser = await _userService.updateUser(
        name: name,
        email: email,
        password: password,
        taxa: taxa,
      );
      _profile = updatedUser;
      AuthController.instance.setCurrentUser(updatedUser);

      // Se a taxa de energia foi atualizada, sincroniza a Dashboard com a nova tarifa
      if (taxa != null && (oldTaxa == null || (oldTaxa - taxa).abs() > 0.001)) {
        DashboardController.instance.loadDashboard();
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void resetError() {
    _errorMessage = null;
    notifyListeners();
  }
}
