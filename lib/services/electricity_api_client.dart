import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gasswatt_mobile/config.dart';
import 'package:gasswatt_mobile/models/electricity.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ElectricityApiClient {
  ElectricityApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<List<ElectricitySurvey>> getElectricity({
    required String token,
  }) async {
    final response = await _client.get(
      _uri('/api/v1/electricity/'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Token $token',
      }
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map <String, dynamic>;
    final dataList = decoded['data'] as List<dynamic>;

    return dataList.map((item) => ElectricitySurvey.fromJson(item as Map<String, dynamic>))
                   .toList(); 
  }

  Future<ElectricitySurvey> createElectricity(
    ElectricitySurvey electricity, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/electricity/'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(electricity.toJson()),
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    return ElectricitySurvey.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<ElectricitySurvey> updateElectricity(
    String id,
    ElectricitySurvey electricity, {
    required String token,
  }) async {
    final response = await _client.patch(
      _uri('/api/v1/electricity/$id/'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(electricity.toJson()),
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    return ElectricitySurvey.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<void> deleteElectricity(
    String id, {
    required String token,
  }) async {
    final response = await _client.delete(
      _uri('/api/v1/electricity/$id/'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Token $token',
      },
    );

    _ensureSuccess(response);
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