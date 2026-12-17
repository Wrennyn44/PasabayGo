import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_strings.dart';
import '../../services/api_client.dart';
import '../../services/supabase_auth_helper.dart';
import '../../services/shared_mock_backend.dart';
import '../../services/storage_service.dart';
import '../models/rider_profile_model.dart';

class RiderAuthResult {
  const RiderAuthResult({
    required this.rider,
    required this.accessToken,
    required this.refreshToken,
  });

  final RiderProfileModel rider;
  final String accessToken;
  final String refreshToken;
}

/// Handles Rider JWT authentication and role-based approval checks.
///
/// Only administrator-approved rider accounts may sign in.
class RiderAuthService {
  RiderAuthService({required this._apiClient});

  final ApiClient _apiClient;

  static const String _keyRiderAccessToken = 'pasabaygo_rider_access_token';
  static const String _keyRiderId = 'pasabaygo_rider_id';
  static const String _keyRiderRemember = 'pasabaygo_rider_remember';
  static const String _keyRiderIdentifier = 'pasabaygo_rider_identifier';

  // In-memory registered rider store (empty by default; populated via Create Account / Google Sign-In).
  final Map<String, ({RiderProfileModel rider, String password})> _mockRiders =
      {};

  Future<RiderAuthResult> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    if (!ApiClient.useMockBackend) {
      final response = await _apiClient.post(
        AppStrings.endpointLogin,
        body: {'identifier': identifier, 'password': password, 'role': 'rider'},
      );
      final rider = RiderProfileModel.fromJson(
        response['rider'] as Map<String, dynamic>,
      );
      if (!rider.isApproved) {
        throw const ApiException(
          message:
              'Your rider account is awaiting administrator authorization.',
          statusCode: 403,
        );
      }
      final access = response['access'] as String;
      final refresh = response['refresh'] as String;
      _apiClient.setAccessToken(access);
      await _persistSession(rider.id, access, rememberMe, identifier);
      return RiderAuthResult(
        rider: rider,
        accessToken: access,
        refreshToken: refresh,
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 650));
    final normalized = identifier.trim().toLowerCase();

    final match = _mockRiders.values.where((entry) {
      return entry.rider.email.toLowerCase() == normalized ||
          entry.rider.phoneNumber == identifier.trim();
    }).firstOrNull;

    if (match == null || match.password != password) {
      throw const ApiException(
        message: 'Invalid rider credentials. Please check and try again.',
        statusCode: 401,
      );
    }

    if (!match.rider.isApproved) {
      throw const ApiException(
        message:
            'Access denied: Your rider account has not been approved by an administrator yet.',
        statusCode: 403,
      );
    }

    const access = 'mock_jwt_rider_access_token';
    const refresh = 'mock_jwt_rider_refresh_token';
    _apiClient.setAccessToken(access);
    await _persistSession(match.rider.id, access, rememberMe, identifier);

    return RiderAuthResult(
      rider: match.rider,
      accessToken: access,
      refreshToken: refresh,
    );
  }

  Future<RiderAuthResult> registerRider({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required VehicleInfoModel vehicle,
  }) async {
    if (!ApiClient.useMockBackend) {
      final response = await _apiClient.post(
        AppStrings.endpointRegister,
        body: {
          'role': 'rider',
          'full_name': fullName,
          'email': email,
          'phone_number': phoneNumber,
          'password': password,
          'vehicle': vehicle.toJson(),
        },
      );
      final rider = RiderProfileModel.fromJson(
        response['rider'] as Map<String, dynamic>,
      );
      final access = response['access'] as String;
      final refresh = response['refresh'] as String;
      _apiClient.setAccessToken(access);
      await _persistSession(rider.id, access, true, email);
      return RiderAuthResult(
        rider: rider,
        accessToken: access,
        refreshToken: refresh,
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 700));
    final normalizedEmail = email.trim().toLowerCase();
    if (_mockRiders.containsKey(normalizedEmail)) {
      throw const ApiException(
        message: 'A rider account with this email already exists.',
        statusCode: 400,
      );
    }

    final newRider = RiderProfileModel(
      id: 'RDR-${10 + _mockRiders.length + 1}',
      fullName: fullName.trim(),
      email: email.trim(),
      phoneNumber: phoneNumber.trim(),
      isApproved: true,
      verificationStatus: 'Verified & Approved',
      availability: RiderAvailability.available,
      rating: 5.0,
      totalCompletedTasks: 0,
      vehicle: vehicle.copyWith(approvalStatus: 'Approved'),
    );
    _mockRiders[normalizedEmail] = (rider: newRider, password: password);

    await SupabaseAuthHelper.registerEmailAccount(
      email: email,
      password: password,
      displayName: fullName,
    );
    SharedMockBackend.instance.recordRiderAccount(
      id: newRider.id,
      fullName: newRider.fullName,
      email: newRider.email,
      phoneNumber: newRider.phoneNumber,
      vehicleType: '${vehicle.vehicleType} (${vehicle.brand} ${vehicle.model})',
      plateNumber: vehicle.plateNumber,
      authProvider: 'Email',
    );
    await StorageService().saveRecordedUser(
      id: newRider.id,
      fullName: newRider.fullName,
      email: newRider.email,
      role: 'Rider',
      authProvider: 'Email',
    );

    const access = 'mock_jwt_rider_access_token';
    const refresh = 'mock_jwt_rider_refresh_token';
    _apiClient.setAccessToken(access);
    await _persistSession(newRider.id, access, true, email);

    return RiderAuthResult(
      rider: newRider,
      accessToken: access,
      refreshToken: refresh,
    );
  }

  Future<RiderAuthResult> loginWithGoogle() async {
    final googleAccount = await SupabaseAuthHelper.signInWithGoogle();
    final normalizedEmail = googleAccount.email.trim().toLowerCase();

    final existing = _mockRiders[normalizedEmail];
    if (existing != null && !existing.rider.isApproved) {
      throw const ApiException(
        message:
            'Access denied: Your rider account has not been approved by an administrator yet.',
        statusCode: 403,
      );
    }

    final rider = existing?.rider ??
        RiderProfileModel(
          id: 'RDR-${10 + _mockRiders.length + 1}',
          fullName: googleAccount.displayName,
          email: googleAccount.email,
          phoneNumber: 'Not provided',
          isApproved: true,
          verificationStatus: 'Verified & Approved',
          availability: RiderAvailability.available,
          rating: 5.0,
          totalCompletedTasks: 0,
          vehicle: const VehicleInfoModel(
            vehicleType: 'Motorcycle',
            brand: 'Honda',
            model: 'Click 125i',
            plateNumber: 'PENDING',
            color: 'Black',
            approvalStatus: 'Pending Review',
          ),
        );

    _mockRiders.putIfAbsent(
      normalizedEmail,
      () => (rider: rider, password: 'google_oauth_${googleAccount.uid}'),
    );

    SharedMockBackend.instance.recordRiderAccount(
      id: rider.id,
      fullName: rider.fullName,
      email: rider.email,
      phoneNumber: rider.phoneNumber,
      vehicleType: rider.vehicle.vehicleType,
      plateNumber: rider.vehicle.plateNumber,
      authProvider: 'Google',
    );
    await StorageService().saveRecordedUser(
      id: rider.id,
      fullName: rider.fullName,
      email: rider.email,
      role: 'Rider',
      authProvider: 'Google',
    );

    const access = 'mock_jwt_google_rider_token';
    const refresh = 'mock_jwt_google_rider_refresh';
    _apiClient.setAccessToken(access);
    await _persistSession(rider.id, access, true, rider.email);

    return RiderAuthResult(
      rider: rider,
      accessToken: access,
      refreshToken: refresh,
    );
  }

  Future<void> _persistSession(
    String riderId,
    String token,
    bool rememberMe,
    String identifier,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRiderAccessToken, token);
    await prefs.setString(_keyRiderId, riderId);
    await prefs.setBool(_keyRiderRemember, rememberMe);
    if (rememberMe) {
      await prefs.setString(_keyRiderIdentifier, identifier.trim());
    } else {
      await prefs.remove(_keyRiderIdentifier);
    }
  }

  Future<RiderProfileModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyRiderAccessToken);
    final riderId = prefs.getString(_keyRiderId);
    if (token == null || token.isEmpty || riderId == null) return null;

    _apiClient.setAccessToken(token);
    if (!ApiClient.useMockBackend) {
      final response = await _apiClient.get(AppStrings.endpointRiderProfile);
      return RiderProfileModel.fromJson(response);
    }

    for (final entry in _mockRiders.values) {
      if (entry.rider.id == riderId && entry.rider.isApproved) {
        return entry.rider;
      }
    }
    return null;
  }

  Future<({bool rememberMe, String? identifier})> getSavedLoginHint() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      rememberMe: prefs.getBool(_keyRiderRemember) ?? false,
      identifier: prefs.getString(_keyRiderIdentifier),
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRiderAccessToken);
    await prefs.remove(_keyRiderId);
  }
}
