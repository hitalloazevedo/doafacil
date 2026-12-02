import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_exception.dart';

/// Camada Data Provider: cliente HTTP REST/JSON centralizado para comunicação
/// com o WebService Node.js do DoaFácil.
class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
    : _http = httpClient ?? http.Client(),
      baseUrl = baseUrl ?? _resolveDefaultBaseUrl();

  static final shared = ApiClient();

  static const _tokenKey = 'doafacil_jwt_token';
  static const _envApiUrl = String.fromEnvironment('API_URL');

  final http.Client _http;
  final String baseUrl;
  String? _cachedToken;

  static String _resolveDefaultBaseUrl() {
    if (_envApiUrl.isNotEmpty) return _envApiUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/v1';
    }
    return 'http://localhost:3000/api/v1';
  }

  Future<String?> getToken() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString(_tokenKey);
    return _cachedToken;
  }

  Future<void> saveToken(String token) async {
    _cachedToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    _cachedToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Uri _buildUri(String path, [Map<String, String?>? queryParameters]) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) return uri;

    final filtered = <String, String>{
      for (final entry in queryParameters.entries)
        if (entry.value != null && entry.value!.isNotEmpty)
          entry.key: entry.value!,
    };
    return filtered.isEmpty ? uri : uri.replace(queryParameters: filtered);
  }

  Future<Map<String, String>> _headers({bool authenticated = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (authenticated) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<dynamic> get(
    String path, {
    Map<String, String?>? queryParameters,
    bool authenticated = false,
  }) async {
    try {
      final response = await _http
          .get(
            _buildUri(path, queryParameters),
            headers: await _headers(authenticated: authenticated),
          )
          .timeout(const Duration(seconds: 12));
      return _decodeResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Tempo esgotado ao conectar com o servidor. Verifique sua internet.',
      );
    } catch (_) {
      throw const ApiException(
        'Não foi possível conectar ao servidor do DoaFácil.',
      );
    }
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) async {
    try {
      final response = await _http
          .post(
            _buildUri(path),
            headers: await _headers(authenticated: authenticated),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 12));
      return _decodeResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Tempo esgotado ao conectar com o servidor. Verifique sua internet.',
      );
    } catch (_) {
      throw const ApiException(
        'Não foi possível conectar ao servidor do DoaFácil.',
      );
    }
  }

  Future<dynamic> patch(
    String path, {
    required Map<String, dynamic> body,
    bool authenticated = true,
  }) async {
    try {
      final response = await _http
          .patch(
            _buildUri(path),
            headers: await _headers(authenticated: authenticated),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      return _decodeResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Tempo esgotado ao conectar com o servidor. Verifique sua internet.',
      );
    } catch (_) {
      throw const ApiException(
        'Não foi possível conectar ao servidor do DoaFácil.',
      );
    }
  }

  dynamic _decodeResponse(http.Response response) {
    final text = utf8.decode(response.bodyBytes);
    final dynamic decoded = text.isNotEmpty ? jsonDecode(text) : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded is Map<String, dynamic>
        ? (decoded['message'] as String? ?? 'Erro inesperado no servidor.')
        : 'Erro inesperado (${response.statusCode}).';
    throw ApiException(message, statusCode: response.statusCode);
  }
}
