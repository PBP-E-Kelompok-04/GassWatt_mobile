import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:gasswatt_mobile/config.dart';
import 'package:gasswatt_mobile/models/transportation.dart';

/// Exception thrown when an API request returns a non-2xx status code.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// HTTP client for the MyPortfolio Django REST Framework backend.
class TransportationApiClient {
  TransportationApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<List<TransportationSurvey>> getTransportationss() async {
    final response = await _client.get(
      _uri('/api/v1/transportations/'),
      headers: const {'Accept': 'application/json'},
    );
    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => TransportationSurvey.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<TransportationSurvey> createTransportations(
    TransportationSurvey transportation, {
    required String token,
  }) async {
    // TODO: Send HTTP POST to /api/v1/projects/ with:
    // - headers: Accept, Content-Type (application/json; charset=UTF-8),
    //   and Authorization ('Token $token')
    // - body: jsonEncode(project.toJson())
    // Call _ensureSuccess(response), decode the JSON object, and return Project.fromJson(...)
    // throw UnimplementedError();
        final response = await _client.post(
      _uri('/api/v1/transportations/'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(transportation.toJson()),
    );
    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return TransportationSurvey.fromJson(decoded);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }
}