import 'package:flutter/foundation.dart';
import '../models/admin_models.dart';
import '../services/admin_auth_service.dart';

/// Manages Administrator authentication state and role-based session guards.
class AdminAuthProvider extends ChangeNotifier {
  AdminAuthProvider({required this._authService});

  final AdminAuthService _authService;

  AdminUserModel? _currentAdmin;
  bool _isLoading = false;
  bool _rememberMe = false;
  String? _savedEmail;
  String? _errorMessage;

  AdminUserModel? get currentAdmin => _currentAdmin;
  bool get isAuthenticated => _currentAdmin != null;
  bool get isLoading => _isLoading;
  bool get rememberMe => _rememberMe;
  String? get savedEmail => _savedEmail;
  String? get errorMessage => _errorMessage;

  Future<bool> initializeSession() async {
    final hint = await _authService.getSavedHint();
    _rememberMe = hint.rememberMe;
    _savedEmail = hint.email;

    final restored = await _authService.restoreSession();
    if (restored != null) {
      _currentAdmin = restored;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<bool> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentAdmin = await _authService.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      _rememberMe = rememberMe;
      _savedEmail = rememberMe ? email.trim() : null;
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

  void updateProfile({
    required String fullName,
    required String email,
    required String phoneNumber,
  }) {
    if (_currentAdmin == null) return;
    _currentAdmin = _currentAdmin!.copyWith(
      fullName: fullName.trim(),
      email: email.trim(),
      phoneNumber: phoneNumber.trim(),
    );
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentAdmin = null;
    _errorMessage = null;
    await _authService.logout();
    notifyListeners();
  }
}
