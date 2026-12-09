import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:gasswatt_mobile/config.dart';
import 'package:gasswatt_mobile/models/faq.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'ApiException($statusCode): $body';
}

class FaqApiClient {
  FaqApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const _path = '/api/v1/faq/';
  static const _timeout = Duration(seconds: 10);

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers([String? token]) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
    if (token != null) 'Authorization': 'Token $token',
  };

  // Publik, tidak perlu login
  Future<List<Faq>> getFaqs() async {
    final response = await _client
        .get(_uri(_path), headers: _headers())
        .timeout(_timeout);
    _ensureSuccess(response);
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    return (decoded['data'] as List<dynamic>)
        .map((e) => Faq.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // create, update, delete hanya untuk superuser
  Future<void> create(Faq faq, {required String token}) async {
    final response = await _client
        .post(
          _uri(_path),
          headers: _headers(token),
          body: jsonEncode(faq.toJson()),
        )
        .timeout(_timeout);
    _ensureSuccess(response);
  }

  Future<void> update(int id, Faq faq, {required String token}) async {
    final response = await _client
        .patch(
          _uri('$_path$id/'),
          headers: _headers(token),
          body: jsonEncode(faq.toJson()),
        )
        .timeout(_timeout);
    _ensureSuccess(response);
  }

  Future<void> delete(int id, {required String token}) async {
    final response = await _client
        .delete(_uri('$_path$id/'), headers: _headers(token))
        .timeout(_timeout);
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw ApiException(response.statusCode, response.body);
  }
}
