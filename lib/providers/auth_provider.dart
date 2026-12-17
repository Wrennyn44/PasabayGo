import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

/// Manages customer authentication state, JWT session persistence, and login/registration.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this._authService,
    required this._storageService,
  });

  final AuthService _authService;
  final StorageService _storageService;

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _rememberMe = false;
  String? _savedIdentifier;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get rememberMe => _rememberMe;
  String? get savedIdentifier => _savedIdentifier;
  String? get errorMessage => _errorMessage;

  Future<bool> initializeSession() async {
    _rememberMe = await _storageService.getRememberMe();
    _savedIdentifier = await _storageService.getSavedIdentifier();
    final restoredUser = await _authService.restoreSession();
    if (restoredUser != null) {
      _currentUser = restoredUser;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<bool> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(
        identifier: identifier,
        password: password,
      );
      _currentUser = result.user;
      _rememberMe = rememberMe;
      _savedIdentifier = rememberMe ? identifier.trim() : null;

      await _storageService.saveAuthTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      await _storageService.saveUser(result.user);
      await _storageService.saveRememberMe(
        remember: rememberMe,
        identifier: identifier.trim(),
      );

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

  Future<bool> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String homeAddress,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.register(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
        homeAddress: homeAddress,
      );
      _currentUser = result.user;

      await _storageService.saveAuthTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      await _storageService.saveUser(result.user);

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

  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.loginWithGoogle();
      _currentUser = result.user;

      await _storageService.saveAuthTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      await _storageService.saveUser(result.user);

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

  void setUpdatedUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    await _storageService.clearAuthSession();
    notifyListeners();
  }
}
