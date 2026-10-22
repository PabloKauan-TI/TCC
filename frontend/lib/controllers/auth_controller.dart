import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api.dart';
import '../services/user_service.dart';

class AuthController extends ChangeNotifier {
  static final AuthController instance = AuthController._internal();
  factory AuthController() => instance;

  final UserService _userService = UserService();

  bool _isAuthenticated = false;
  bool _isCheckingAuth = true;
  bool _isLoading = false;
  UserModel? _currentUser;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  bool get isCheckingAuth => _isCheckingAuth;
  bool get isLoading => _isLoading;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  AuthController._internal() {
    ApiClient.onUnauthorized = handleUnauthorized;
    checkAuth();
  }

  void handleUnauthorized() {
    _isAuthenticated = false;
    _currentUser = null;
    notifyListeners();
  }

  Future<void> checkAuth() async {
    _isCheckingAuth = true;
    notifyListeners();

    try {
      final hasToken = await _userService.hasValidToken();
      _isAuthenticated = hasToken;
      if (hasToken) {
        try {
          _currentUser = await _userService.getUserProfile();
        } catch (_) {
          // Token válido mas falha em buscar profile não desloga imediatamente
        }
      }
    } catch (_) {
      _isAuthenticated = false;
    } finally {
      _isCheckingAuth = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _userService.login(email, password);
      _currentUser = user;
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void setCurrentUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    try {
      _currentUser = await _userService.getUserProfile();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? email,
    String? password,
    double? taxa,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedUser = await _userService.updateUser(
        name: name,
        email: email,
        password: password,
        taxa: taxa,
      );
      _currentUser = updatedUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _userService.logout();
    } finally {
      _isAuthenticated = false;
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
    }
  }
}
