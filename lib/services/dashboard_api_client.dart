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
class DashboardApiClient {
    DashboardApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
        : _client = client ?? http.Client();

    final http.Client _client;
    final String baseUrl;
    final String tempToken =
        '5ee6cd7ae961921e16bcce5c15c57d6bc7113ffa'; // placeholder token (rahasia)

    Uri _uri(String path) => Uri.parse('$baseUrl$path');

    Map<String, String> _headers({String? token}) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token ${token ?? tempToken}',
    };

    Future<Map<String, dynamic>> getWeeklyTarget({String? token}) async {
      final response = await _client.get(
      _uri('/api/v1/targets/weekly/'),
      headers: _headers(token: token),
      );
      _ensureSuccess(response);

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded['data'] as Map<String, dynamic>;
    }

    Future<List<String>> getRecommendations({String? token}) async {
      final response = await _client.get(
          _uri('/api/v1/recommendations/'),
          headers: _headers(token: token),
      );
      _ensureSuccess(response);

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final dataList = decoded['data'] as List<dynamic>? ?? [];
      return dataList.map((e) => e.toString()).toList();
    }

    Future<Map<String, dynamic>> getElectricityChart({
      required String token,
    }) async {
      final response = await _client.get(
        _uri('/api/v1/electricity/chart/'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Token $token',
        }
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
