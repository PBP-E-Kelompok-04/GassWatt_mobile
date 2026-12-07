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
  final String tempToken =
      '5ee6cd7ae961921e16bcce5c15c57d6bc7113ffa'; // placeholder token (rahasia)

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers({String? token}) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
    'Authorization': 'Token ${token ?? tempToken}',
  };

  TransportationSurvey _surveyFromResponse(http.Response response) {
    _ensureSuccess(response);
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = decoded['data'] as Map<String, dynamic>;
    return TransportationSurvey.fromJson(data);
  }

  Future<List<TransportationSurvey>> getTransportations() async {
    final response = await _client.get(
      _uri('/api/v1/transportations/'),
      headers: _headers(),
    );
    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final dataList = decoded['data'] as List<dynamic>;

    return dataList
        .map(
          (item) => TransportationSurvey.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<TransportationSurvey> createTransportation(
    TransportationSurvey transportation, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/transportations/'),
      headers: _headers(token: token),
      body: jsonEncode(transportation.toJson()),
    );
    return _surveyFromResponse(response);
  }

  Future<TransportationSurvey> updateTransportation(
    String id,
    TransportationSurvey transportation,
  ) async {
    final response = await _client.put(
      _uri('/api/v1/transportations/$id/'),
      headers: _headers(),
      body: jsonEncode(transportation.toJson()),
    );
    return _surveyFromResponse(response);
  }

  Future<void> deleteTransportation(String id) async {
    final response = await _client.delete(
      _uri('/api/v1/transportations/$id/'),
      headers: _headers(),
    );
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }
}
