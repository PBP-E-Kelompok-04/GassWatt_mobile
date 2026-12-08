import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gasswatt_mobile/config.dart';
import 'package:gasswatt_mobile/models/reusable_item.dart';
import 'package:gasswatt_mobile/services/survey_api_client/transportation_api_client.dart'
    show ApiException;

class ReusableApiClient {
  ReusableApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  // Sesuaikan dengan main/api_urls.py kalau path-nya berbeda
  static const _path = '/api/v1/reusable/';

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers(String token) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      };

  Future<List<ReusableItemSurvey>> getItems({required String token}) async {
    final response = await _client
        .get(_uri(_path), headers: _headers(token))
        .timeout(const Duration(seconds: 10));
    _ensureSuccess(response);
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final raw = decoded is Map<String, dynamic> ? decoded['data'] : decoded;
    return (raw as List<dynamic>)
        .map((e) => ReusableItemSurvey.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> create(ReusableItemSurvey item, {required String token}) async {
    final response = await _client.post(
      _uri(_path),
      headers: _headers(token),
      body: jsonEncode(item.toJson()),
    );
    _ensureSuccess(response);
  }

  Future<void> update(String id, ReusableItemSurvey item,
      {required String token}) async {
    final response = await _client.patch(
      _uri('$_path$id/'),
      headers: _headers(token),
      body: jsonEncode(item.toJson()),
    );
    _ensureSuccess(response);
  }

  Future<void> delete(String id, {required String token}) async {
    final response = await _client.delete(
      _uri('$_path$id/'),
      headers: _headers(token),
    );
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw ApiException(response.statusCode, response.body);
  }
}