import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api',
  );

  static const String mediaBaseUrl = String.fromEnvironment(
    'MEDIA_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );
  static const String _tokenKey = 'auth_access_token';

  final http.Client _client;
  String? _accessToken;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  // Call once at app startup.
  Future<void> loadToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token != null && token.isNotEmpty) {
        _accessToken = token;
      }
    } catch (_) {}
  }

  String? get accessToken => _accessToken;
  bool get isLoggedIn => _accessToken != null && _accessToken!.isNotEmpty;

  void setToken(String? token) {
    _accessToken = token;
    if (token != null && token.isNotEmpty) {
      SharedPreferences.getInstance()
          .then((prefs) => prefs.setString(_tokenKey, token))
          .catchError((_) {});
    } else {
      SharedPreferences.getInstance()
          .then((prefs) => prefs.remove(_tokenKey))
          .catchError((_) {});
    }
  }

  void clearToken() => setToken(null);

  Map<String, String> _headers({bool json = true}) {
    final headers = <String, String>{};
    if (json) headers['Content-Type'] = 'application/json';
    if (_accessToken != null) headers['Authorization'] = 'Bearer $_accessToken';
    return headers;
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client.get(uri, headers: _headers());
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> postJson(String path, Object body) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client.post(
      uri,
      headers: _headers(),
      body: jsonEncode(body),
    );
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> putJson(String path, Object body) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client.put(
      uri,
      headers: _headers(),
      body: jsonEncode(body),
    );
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> patchJson(String path, Object body) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client.patch(
      uri,
      headers: _headers(),
      body: jsonEncode(body),
    );
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> deleteJson(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client.delete(uri, headers: _headers());
    return _decodeResponse(response);
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final trimmed = response.body.trim();

    if (trimmed.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {};
      }
      throw ApiException(response.statusCode, 'Empty response', 'empty');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(trimmed);
    } catch (_) {
      throw ApiException(
        response.statusCode,
        'Server returned non-JSON response: ${trimmed.substring(0, trimmed.length.clamp(0, 120))}',
        'invalid_response',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) return decoded;
      return {'data': decoded};
    }

    String message = 'Request failed';
    if (decoded is Map) {
      final detail = decoded['detail'];
      final error = decoded['error'];
      if (detail is String) {
        message = detail;
      } else if (error is String) {
        message = error;
      } else if (decoded.isNotEmpty) {
        final first = decoded.values.first;
        message = first is List ? first.join(', ') : first.toString();
      }
    }

    throw ApiException(
      response.statusCode,
      message,
      (decoded is Map && decoded['code'] is String)
          ? decoded['code'] as String
          : 'error',
    );
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final String code;

  ApiException(this.statusCode, this.message, this.code);

  @override
  String toString() => 'ApiException($statusCode: $message [$code])';
}