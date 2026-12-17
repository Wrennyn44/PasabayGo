import 'package:flutter/foundation.dart';
import '../models/rider_profile_model.dart';
import '../services/rider_auth_service.dart';

/// Manages Rider authentication state and approved-account enforcement.
class RiderAuthProvider extends ChangeNotifier {
  RiderAuthProvider({required this._authService});

  final RiderAuthService _authService;

  RiderProfileModel? _currentRider;
  bool _isLoading = false;
  bool _rememberMe = false;
  String? _savedIdentifier;
  String? _errorMessage;

  RiderProfileModel? get currentRider => _currentRider;
  bool get isAuthenticated => _currentRider != null && _currentRider!.isApproved;
  bool get isLoading => _isLoading;
  bool get rememberMe => _rememberMe;
  String? get savedIdentifier => _savedIdentifier;
  String? get errorMessage => _errorMessage;

  Future<bool> initializeSession() async {
    final hint = await _authService.getSavedLoginHint();
    _rememberMe = hint.rememberMe;
    _savedIdentifier = hint.identifier;

    final restored = await _authService.restoreSession();
    if (restored != null && restored.isApproved) {
      _currentRider = restored;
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
        rememberMe: rememberMe,
      );
      _currentRider = result.rider;
      _rememberMe = rememberMe;
      _savedIdentifier = rememberMe ? identifier.trim() : null;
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
      _currentRider = result.rider;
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

  Future<bool> registerRider({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required VehicleInfoModel vehicle,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.registerRider(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        password: password,
        vehicle: vehicle,
      );
      _currentRider = result.rider;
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

  void setUpdatedRider(RiderProfileModel rider) {
    _currentRider = rider;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentRider = null;
    _errorMessage = null;
    await _authService.logout();
    notifyListeners();
  }
}
