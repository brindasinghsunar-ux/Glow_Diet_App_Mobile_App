import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../core/api_exception.dart';

class ApiClient {
  ApiClient({http.Client? client, this.token})
    : _client = client ?? http.Client();

  final http.Client _client;
  String? Function()? token;

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) {
    return _send('GET', path, query: query);
  }

  Future<Map<String, dynamic>> post(String path, [Map<String, dynamic>? body]) {
    return _send('POST', path, body: body);
  }

  Future<Map<String, dynamic>> put(String path, [Map<String, dynamic>? body]) {
    return _send('PUT', path, body: body);
  }

  Future<Map<String, dynamic>> delete(String path) {
    return _send('DELETE', path);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: query);
    final headers = <String, String>{'Content-Type': 'application/json'};
    final bearer = token?.call();
    if (bearer != null && bearer.isNotEmpty) {
      headers['Authorization'] = 'Bearer $bearer';
    }
    try {
      late http.Response response;
      switch (method) {
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 20));
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(const Duration(seconds: 20));
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 20));
        default:
          response = await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 20));
      }
      return _decode(response);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw ApiException(
        'Glow Diet cannot reach the server. Start the backend, then try again.',
      );
    } on TimeoutException {
      throw ApiException('The server took too long to respond.');
    } on http.ClientException {
      throw ApiException(
        'The connection was interrupted. Check that the API is running.',
      );
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> json = {};
    if (response.body.isNotEmpty) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) json = decoded;
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return json;
    final error = json['error'];
    String message = 'Something went wrong. Please try again.';
    Map<String, dynamic>? safety;
    if (error is Map) {
      message = (error['message'] ?? message).toString();
      if (error['safety'] is Map) {
        safety = Map<String, dynamic>.from(error['safety'] as Map);
      }
    }
    throw ApiException(message, status: response.statusCode, safety: safety);
  }
}
