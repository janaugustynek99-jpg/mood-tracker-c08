import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config.dart';
import 'auth_service.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

class ApiClient {
  final String baseUrl;
  final AuthService _authService;
  final http.Client _client;

  ApiClient({
    this.baseUrl = apiBaseUrl,
    AuthService? authService,
    http.Client? client,
  })  : _authService = authService ?? AuthService(),
        _client = client ?? http.Client();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Sends a request; on 401 refreshes the session once and retries.
  Future<http.Response> _send(
    String method,
    String endpoint,
    Future<http.Response> Function(Uri url, Map<String, String> headers)
        request,
  ) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      var response = await request(url, await _getHeaders());
      if (response.statusCode == 401 && await _authService.refreshTokens()) {
        response = await request(url, await _getHeaders());
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          '$method $endpoint failed',
          statusCode: response.statusCode,
        );
      }
      return response;
    } on SocketException {
      throw ApiException('No internet connection. Please check your network.');
    } on HttpException {
      throw ApiException('Server error. Please try again later.');
    }
  }

  dynamic _decode(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw ApiException('Invalid response from server.');
    }
  }

  Future<dynamic> get(String endpoint) async {
    final response = await _send(
        'GET', endpoint, (url, headers) => _client.get(url, headers: headers));
    return _decode(response);
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final response = await _send(
      'POST',
      endpoint,
      (url, headers) =>
          _client.post(url, headers: headers, body: jsonEncode(body)),
    );
    return _decode(response);
  }

  Future<void> delete(String endpoint) async {
    await _send('DELETE', endpoint,
        (url, headers) => _client.delete(url, headers: headers));
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    final response = await _send(
      'PUT',
      endpoint,
      (url, headers) =>
          _client.put(url, headers: headers, body: jsonEncode(body)),
    );
    return _decode(response);
  }
}
