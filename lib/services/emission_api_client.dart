import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:gasswatt_mobile/config.dart';

/// Exception thrown when an API request returns a non-2xx status code.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// HTTP client for the MyPortfolio Django REST Framework backend.
class EmissionApiClient {
    EmissionApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
        : _client = client ?? http.Client();

    final http.Client _client;
    final String baseUrl;

    Uri _uri(String path) => Uri.parse('$baseUrl$path');

    Map<String, String> _headers({required String token}) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
    };

    Future<Map<String, dynamic>> getEmissionDashboard({
      required String token,
    }) async {
        final response = await _client.get(
        _uri('/api/v1/emissions/dashboard/'),
        headers: _headers(token: token),
        );
        _ensureSuccess(response);

        return jsonDecode(response.body) as Map<String, dynamic>;
    }

    Future<Map<String, dynamic>> getEmissionChart({
      required String token,
    }) async {
        final response = await _client.get(
            _uri('/api/v1/emissions/chart/'),
            headers: _headers(token: token),
        );
        _ensureSuccess(response);

        return jsonDecode(response.body) as Map<String, dynamic>;
    }

    void _ensureSuccess(http.Response response) {
        if (response.statusCode >= 200 && response.statusCode < 300) {
        return;
        }
        throw ApiException(response.statusCode, response.body);
    }

}
