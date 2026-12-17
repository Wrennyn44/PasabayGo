import '../core/constants/app_strings.dart';
import '../models/user_model.dart';
import 'api_client.dart';
import 'supabase_auth_helper.dart';
import 'shared_mock_backend.dart';
import 'storage_service.dart';

class AuthResult {
  const AuthResult({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  final UserModel user;
  final String accessToken;
  final String refreshToken;
}

/// Handles customer authentication and profile updates.
///
/// Uses mock authentication while [ApiClient.useMockBackend] is `true`, and is
/// structured to switch seamlessly to Django REST Framework JWT endpoints.
class AuthService {
  AuthService({
    required this._apiClient,
    required this._storageService,
  });

  final ApiClient _apiClient;
  final StorageService _storageService;

  // In-memory registered user store (empty by default; populated via Create Account / Google Sign-In).
  final Map<String, ({UserModel user, String password})> _mockUsers = {};

  Future<AuthResult> login({
    required String identifier,
    required String password,
  }) async {
    if (!ApiClient.useMockBackend) {
      final response = await _apiClient.post(
        AppStrings.endpointLogin,
        body: {'identifier': identifier, 'password': password},
      );
      final user = UserModel.fromJson(
        response['user'] as Map<String, dynamic>,
      );
      final access = response['access'] as String;
      final refresh = response['refresh'] as String;
      _apiClient.setAccessToken(access);
      return AuthResult(user: user, accessToken: access, refreshToken: refresh);
    }

    await Future<void>.delayed(const Duration(milliseconds: 700));
    final normalized = identifier.trim().toLowerCase();

    final match = _mockUsers.values.where((entry) {
      return entry.user.email.toLowerCase() == normalized ||
          entry.user.phoneNumber == identifier.trim();
    }).firstOrNull;

    if (match == null || match.password != password) {
      throw const ApiException(
        message: 'Invalid email/phone number or password. Please try again.',
        statusCode: 401,
      );
    }

    const access = 'mock_jwt_access_token_pasabaygo';
    const refresh = 'mock_jwt_refresh_token_pasabaygo';
    _apiClient.setAccessToken(access);
    return AuthResult(
      user: match.user,
      accessToken: access,
      refreshToken: refresh,
    );
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String homeAddress,
  }) async {
    if (!ApiClient.useMockBackend) {
      final response = await _apiClient.post(
        AppStrings.endpointRegister,
        body: {
          'full_name': fullName,
          'email': email,
          'phone_number': phoneNumber,
          'password': password,
          'home_address': homeAddress,
        },
      );
      final user = UserModel.fromJson(
        response['user'] as Map<String, dynamic>,
      );
      final access = response['access'] as String;
      final refresh = response['refresh'] as String;
      _apiClient.setAccessToken(access);
      return AuthResult(user: user, accessToken: access, refreshToken: refresh);
    }

    await Future<void>.delayed(const Duration(milliseconds: 800));
    final normalizedEmail = email.trim().toLowerCase();
    if (_mockUsers.containsKey(normalizedEmail)) {
      throw const ApiException(
        message: 'An account with this email already exists.',
        statusCode: 400,
      );
    }

    final newUser = UserModel(
      id: 'CUST-${1000 + _mockUsers.length + 1}',
      fullName: fullName.trim(),
      email: email.trim(),
      phoneNumber: phoneNumber.trim(),
      homeAddress: homeAddress.trim(),
    );
    _mockUsers[normalizedEmail] = (user: newUser, password: password);

    await SupabaseAuthHelper.registerEmailAccount(
      email: email,
      password: password,
      displayName: fullName,
    );
    SharedMockBackend.instance.recordCustomerAccount(
      id: newUser.id,
      fullName: newUser.fullName,
      email: newUser.email,
      phoneNumber: newUser.phoneNumber,
      homeAddress: newUser.homeAddress,
      authProvider: 'Email',
    );
    await _storageService.saveRecordedUser(
      id: newUser.id,
      fullName: newUser.fullName,
      email: newUser.email,
      role: 'Customer',
      authProvider: 'Email',
    );

    const access = 'mock_jwt_access_token_pasabaygo';
    const refresh = 'mock_jwt_refresh_token_pasabaygo';
    _apiClient.setAccessToken(access);
    return AuthResult(
      user: newUser,
      accessToken: access,
      refreshToken: refresh,
    );
  }

  Future<AuthResult> loginWithGoogle() async {
    final googleAccount = await SupabaseAuthHelper.signInWithGoogle();
    final normalizedEmail = googleAccount.email.trim().toLowerCase();

    final existing = _mockUsers[normalizedEmail];
    final user = existing?.user ??
        UserModel(
          id: 'CUST-${1000 + _mockUsers.length + 1}',
          fullName: googleAccount.displayName,
          email: googleAccount.email,
          phoneNumber: 'Not provided',
          homeAddress: 'Quezon City (Update in Profile)',
        );

    _mockUsers.putIfAbsent(
      normalizedEmail,
      () => (user: user, password: 'google_oauth_${googleAccount.uid}'),
    );

    SharedMockBackend.instance.recordCustomerAccount(
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      phoneNumber: user.phoneNumber,
      homeAddress: user.homeAddress,
      authProvider: 'Google',
    );
    await _storageService.saveRecordedUser(
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      role: 'Customer',
      authProvider: 'Google',
    );

    const access = 'mock_jwt_google_customer_token';
    const refresh = 'mock_jwt_google_customer_refresh';
    _apiClient.setAccessToken(access);
    return AuthResult(user: user, accessToken: access, refreshToken: refresh);
  }

  Future<UserModel?> restoreSession() async {
    final token = await _storageService.getAccessToken();
    if (token == null || token.isEmpty) return null;
    _apiClient.setAccessToken(token);
    if (!ApiClient.useMockBackend) {
      final response = await _apiClient.get(AppStrings.endpointProfile);
      return UserModel.fromJson(response);
    }
    return _storageService.getUser();
  }

  Future<UserModel> updateProfile(UserModel updatedUser) async {
    if (!ApiClient.useMockBackend) {
      final response = await _apiClient.put(
        AppStrings.endpointProfile,
        body: updatedUser.toJson(),
      );
      return UserModel.fromJson(response);
    }

    await Future<void>.delayed(const Duration(milliseconds: 500));
    final key = updatedUser.email.toLowerCase();
    final existing = _mockUsers[key];
    if (existing != null) {
      _mockUsers[key] = (user: updatedUser, password: existing.password);
    }
    await _storageService.saveUser(updatedUser);
    return updatedUser;
  }

  Future<void> changePassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final key = email.toLowerCase();
    final existing = _mockUsers[key];
    if (existing != null && existing.password != currentPassword) {
      throw const ApiException(
        message: 'Current password is incorrect.',
        statusCode: 400,
      );
    }
    if (existing != null) {
      _mockUsers[key] = (user: existing.user, password: newPassword);
    }
  }
}
