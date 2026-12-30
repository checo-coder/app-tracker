import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

typedef JsonHeaders = Map<String, String>;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  // Puerto 5078 alineado con launchSettings.json del backend .NET
  static const int _port = 5078;

  // En emulador Android usa 10.0.2.2; en Windows/iOS/Web usa localhost
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$_port/api';
    }
    return 'http://localhost:$_port/api';
  }

  // Token JWT en memoria para inyectarlo en todos los endpoints protegidos ([Authorize])
  static String? _token;

  static String? get token => _token;
  static bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  // Construye los headers globales e inyecta el JWT si existe
  Future<JsonHeaders> _getHeaders() async {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null && _token!.isNotEmpty)
        'Authorization': 'Bearer $_token',
    };
  }

  Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();

    return _sendRequest(() => http.get(url, headers: headers));
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();

    return _sendRequest(
      () => http.post(url, headers: headers, body: jsonEncode(body)),
    );
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();

    return _sendRequest(
      () => http.put(url, headers: headers, body: jsonEncode(body)),
    );
  }

  Future<dynamic> patch(String endpoint, [Map<String, dynamic>? body]) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();

    return _sendRequest(
      () => http.patch(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<dynamic> delete(String endpoint) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders();

    return _sendRequest(() => http.delete(url, headers: headers));
  }

  Future<dynamic> _sendRequest(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 12));
      return _handleResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Tiempo de espera agotado al conectar con el servidor.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'No se pudo conectar con el servidor. Verifica que la API .NET esté ejecutándose.',
      );
    }
  }

  // Centraliza la lectura de respuestas y extrae el campo "mensaje" del backend .NET
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    final backendMessage = _extractErrorMessage(response.body);

    if (response.statusCode == 400) {
      throw ApiException(
        backendMessage ?? 'Datos inválidos. Verifica la información enviada.',
        statusCode: 400,
      );
    } else if (response.statusCode == 401) {
      throw ApiException(
        backendMessage ??
            'No autorizado: revisa tus credenciales o inicia sesión de nuevo.',
        statusCode: 401,
      );
    } else if (response.statusCode == 404) {
      throw ApiException(
        backendMessage ?? 'Recurso no encontrado en el servidor.',
        statusCode: 404,
      );
    } else {
      throw ApiException(
        backendMessage ?? 'Error del servidor (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }
  }

  String? _extractErrorMessage(String responseBody) {
    if (responseBody.isEmpty) return null;

    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is Map<String, dynamic>) {
        // Formato propio del backend: { "mensaje": "..." }
        if (decoded['mensaje'] is String) {
          return decoded['mensaje'] as String;
        }

        // Formato ValidationProblemDetails de ASP.NET Core: { "errors": { "Campo": ["..."] } }
        final errors = decoded['errors'];
        if (errors is Map<String, dynamic> && errors.isNotEmpty) {
          final firstFieldErrors = errors.values.first;
          if (firstFieldErrors is List && firstFieldErrors.isNotEmpty) {
            return firstFieldErrors.first.toString();
          }
        }
      }
    } catch (_) {
      return null;
    }

    return null;
  }
}
