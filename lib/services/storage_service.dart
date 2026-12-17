import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/address_model.dart';
import '../models/user_model.dart';

/// Persistent local storage wrapper backed by [SharedPreferences].
class StorageService {
  static const String _keyAccessToken = 'pasabaygo_access_token';
  static const String _keyRefreshToken = 'pasabaygo_refresh_token';
  static const String _keyRememberMe = 'pasabaygo_remember_me';
  static const String _keySavedIdentifier = 'pasabaygo_saved_identifier';
  static const String _keyUserJson = 'pasabaygo_user_json';
  static const String _keyAddressesJson = 'pasabaygo_addresses_json';
  static const String _keyDefaultPayment = 'pasabaygo_default_payment';
  static const String _keyRecordedUsersJson = 'pasabaygo_recorded_users_json';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> saveAuthTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await _prefs;
    await prefs.setString(_keyAccessToken, accessToken);
    await prefs.setString(_keyRefreshToken, refreshToken);
  }

  Future<String?> getAccessToken() async {
    final prefs = await _prefs;
    return prefs.getString(_keyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    final prefs = await _prefs;
    return prefs.getString(_keyRefreshToken);
  }

  Future<void> clearAuthSession() async {
    final prefs = await _prefs;
    await prefs.remove(_keyAccessToken);
    await prefs.remove(_keyRefreshToken);
    await prefs.remove(_keyUserJson);
  }

  Future<void> saveRememberMe({
    required bool remember,
    String? identifier,
  }) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyRememberMe, remember);
    if (remember && identifier != null) {
      await prefs.setString(_keySavedIdentifier, identifier);
    } else if (!remember) {
      await prefs.remove(_keySavedIdentifier);
    }
  }

  Future<bool> getRememberMe() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyRememberMe) ?? false;
  }

  Future<String?> getSavedIdentifier() async {
    final prefs = await _prefs;
    return prefs.getString(_keySavedIdentifier);
  }

  Future<void> saveUser(UserModel user) async {
    final prefs = await _prefs;
    await prefs.setString(_keyUserJson, jsonEncode(user.toJson()));
  }

  Future<UserModel?> getUser() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyUserJson);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveAddresses(List<AddressModel> addresses) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(addresses.map((e) => e.toJson()).toList());
    await prefs.setString(_keyAddressesJson, encoded);
  }

  Future<List<AddressModel>?> getAddresses() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyAddressesJson);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDefaultPaymentMethod(String methodName) async {
    final prefs = await _prefs;
    await prefs.setString(_keyDefaultPayment, methodName);
  }

  Future<String?> getDefaultPaymentMethod() async {
    final prefs = await _prefs;
    return prefs.getString(_keyDefaultPayment);
  }

  Future<void> saveRecordedUser({
    required String id,
    required String fullName,
    required String email,
    required String role,
    required String authProvider,
  }) async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyRecordedUsersJson);
    final List<dynamic> list =
        (raw != null && raw.isNotEmpty) ? jsonDecode(raw) as List<dynamic> : [];

    final normalized = email.trim().toLowerCase();
    list.removeWhere(
      (e) =>
          (e as Map<String, dynamic>)['email']?.toString().toLowerCase() ==
          normalized,
    );
    list.insert(0, {
      'id': id,
      'full_name': fullName.trim(),
      'email': email.trim(),
      'role': role,
      'auth_provider': authProvider,
      'created_at': DateTime.now().toIso8601String(),
    });
    await prefs.setString(_keyRecordedUsersJson, jsonEncode(list));
  }

  Future<List<Map<String, dynamic>>> getRecordedUsers() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyRecordedUsersJson);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
}
