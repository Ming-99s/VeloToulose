import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:velo_toulose/core/network/api_config.dart';
import 'package:velo_toulose/repositories/local/pref_repository.dart';

/// Thrown for every failed request. [toString] is the server's message,
/// so ViewModels can show it directly.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  bool get isNotFound => statusCode == 404;
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Sends JSON requests to the backend and attaches the login token.
class ApiClient {
  ApiClient({
    required this.preferences,
    String? baseUrl,
    http.Client? httpClient,
  }) : baseUrl = baseUrl ?? ApiConfig.baseUrl,
       _http = httpClient ?? http.Client();

  final String baseUrl;
  final PreferencesRepository preferences;
  final http.Client _http;

  String? _token;
  bool _tokenLoaded = false;

  Future<bool> get hasToken async {
    await _loadToken();
    return _token != null;
  }

  /// Saves (or clears, with null) the token returned by login/register.
  Future<void> setToken(String? token) async {
    _token = token;
    _tokenLoaded = true;
    if (token == null) {
      await preferences.clearAuthToken();
    } else {
      await preferences.saveAuthToken(token);
    }
  }

  Future<dynamic> get(String path) => _send('GET', path);
  Future<dynamic> post(String path, [Object? body]) => _send('POST', path, body);
  Future<dynamic> patch(String path, [Object? body]) => _send('PATCH', path, body);

  Future<void> _loadToken() async {
    if (_tokenLoaded) return;
    _token = await preferences.getAuthToken();
    _tokenLoaded = true;
  }

  Future<dynamic> _send(String method, String path, [Object? body]) async {
    await _loadToken();

    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json';
    if (_token != null) request.headers['Authorization'] = 'Bearer $_token';
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(ApiConfig.timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException('The server took too long to respond. Please try again.');
    } catch (_) {
      throw ApiException('Cannot reach the server at $baseUrl. Is the backend running?');
    }

    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(response.body);
      } on FormatException {
        data = null;
      }
    }

    if (response.statusCode >= 400) {
      final message = data is Map && data['error'] is String
          ? data['error'] as String
          : 'Request failed (${response.statusCode})';
      throw ApiException(message, response.statusCode);
    }
    return data;
  }
}
