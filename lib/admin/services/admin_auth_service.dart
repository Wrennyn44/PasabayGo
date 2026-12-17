import 'package:shared_preferences/shared_preferences.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/services/api_client.dart';
import '../models/admin_models.dart';

/// Handles Administrator JWT authentication and strict role enforcement.
///
/// Only authorized administrator accounts may sign in; customer and rider
/// accounts are rejected.
class AdminAuthService {
  AdminAuthService({required this._apiClient});

  final ApiClient _apiClient;

  static const String _keyAdminToken = 'pasabaygo_admin_token';
  static const String _keyAdminRemember = 'pasabaygo_admin_remember';
  static const String _keyAdminEmail = 'pasabaygo_admin_email';

  static const AdminUserModel _defaultAdmin = AdminUserModel(
    id: 'ADM-001',
    fullName: 'PASABAYGO Admin',
    email: AppStrings.demoAdminEmail,
    phoneNumber: '(02) 8555-0199',
    roleTitle: 'Super Administrator',
  );

  static const AdminUserModel _adminGoAccount = AdminUserModel(
    id: 'ADM-002',
    fullName: 'AdminGO',
    email: 'admingo@pasabaygo.local',
    phoneNumber: '(02) 8555-0199',
    roleTitle: 'Super Administrator',
  );

  static const List<({String username, String email, String password, AdminUserModel profile})>
      _authorizedAdmins = [
    (
      username: 'admingo',
      email: 'admingo@pasabaygo.local',
      password: 'admin123',
      profile: _adminGoAccount,
    ),
    (
      username: 'admin',
      email: AppStrings.demoAdminEmail,
      password: AppStrings.demoAdminPassword,
      profile: _defaultAdmin,
    ),
  ];

  Future<AdminUserModel> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    if (!ApiClient.useMockBackend) {
      final res = await _apiClient.post(
        AppStrings.endpointLogin,
        body: {'identifier': email, 'password': password, 'role': 'admin'},
      );
      final token = res['access'] as String? ?? '';
      _apiClient.setAccessToken(token);
      await _persist(token, rememberMe, email);
      return _adminGoAccount;
    }

    await Future<void>.delayed(const Duration(milliseconds: 550));
    final normalized = email.trim().toLowerCase();

    final match = _authorizedAdmins.where((entry) {
      return (entry.username == normalized || entry.email == normalized) &&
          entry.password == password;
    }).firstOrNull;

    if (match == null) {
      throw const ApiException(
        message:
            'Unauthorized: Invalid administrator credentials or insufficient permissions.',
        statusCode: 403,
      );
    }

    const token = 'mock_jwt_admin_access_token';
    _apiClient.setAccessToken(token);
    await _persist(token, rememberMe, email);
    return match.profile;
  }

  Future<void> _persist(
    String token,
    bool rememberMe,
    String email,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAdminToken, token);
    await prefs.setBool(_keyAdminRemember, rememberMe);
    if (rememberMe) {
      await prefs.setString(_keyAdminEmail, email.trim());
    } else {
      await prefs.remove(_keyAdminEmail);
    }
  }

  Future<AdminUserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyAdminToken);
    if (token == null || token.isEmpty) return null;
    _apiClient.setAccessToken(token);
    final saved = (prefs.getString(_keyAdminEmail) ?? '').trim().toLowerCase();
    for (final entry in _authorizedAdmins) {
      if (entry.username == saved || entry.email == saved) {
        return entry.profile;
      }
    }
    return _adminGoAccount;
  }

  Future<({bool rememberMe, String? email})> getSavedHint() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      rememberMe: prefs.getBool(_keyAdminRemember) ?? false,
      email: prefs.getString(_keyAdminEmail),
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAdminToken);
  }
}
