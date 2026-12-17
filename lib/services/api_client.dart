import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/app_strings.dart';

/// Thin HTTP client configured for future Django REST Framework + JWT integration.
///
/// Toggle [useMockBackend] to `false` once the Django API is deployed.
class ApiClient {
  ApiClient({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  static const bool useMockBackend = true;

  final http.Client _httpClient;
  String? _accessToken;

  void setAccessToken(String? token) {
    _accessToken = token;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_accessToken != null && _accessToken!.isNotEmpty)
          'Authorization': 'Bearer $_accessToken',
      };

  Future<Map<String, dynamic>> get(String endpoint) async {
    final uri = Uri.parse('${AppStrings.apiBaseUrl}$endpoint');
    final response = await _httpClient.get(uri, headers: _headers);
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${AppStrings.apiBaseUrl}$endpoint');
    final response = await _httpClient.post(
      uri,
      headers: _headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${AppStrings.apiBaseUrl}$endpoint');
    final response = await _httpClient.put(
      uri,
      headers: _headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _decodeResponse(response);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final decoded = response.body.isNotEmpty
        ? jsonDecode(response.body) as Map<String, dynamic>
        : <String, dynamic>{};
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    throw ApiException(
      message: decoded['detail'] as String? ??
          decoded['message'] as String? ??
          'Request failed (${response.statusCode})',
      statusCode: response.statusCode,
    );
  }
}

class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
