import 'dart:convert';
import 'package:gasswatt_mobile/config.dart';
import 'package:http/http.dart' as http;

typedef JsonMap = Map<String, dynamic>;

class AdminApiException implements Exception {
  final String message;
  final int? statusCode;

  AdminApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class AdminService {
  static String get baseUrl => apiUrl;
      

  final String? token;
  final http.Client _client;

  AdminService({this.token, http.Client? client})
      : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null && token!.isNotEmpty)
          'Authorization': 'Token $token',
      };

  dynamic _parseResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    }

    String errorMessage = 'Terjadi kesalahan (${response.statusCode})';
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map) {
          errorMessage = (decoded['detail'] ??
                  decoded['error'] ??
                  decoded['message'] ??
                  errorMessage)
              .toString();
        }
      } catch (_) {}
    }

    if (response.statusCode == 401) {
      errorMessage = 'Sesi berakhir atau belum login. Silakan login kembali.';
    } else if (response.statusCode == 403) {
      errorMessage = 'Akses ditolak. Halaman ini khusus untuk Admin.';
    }

    throw AdminApiException(errorMessage, statusCode: response.statusCode);
  }

  /// `GET /api/v1/admin/dashboard/`
  Future<JsonMap> getDashboardSummary() async {
    final response = await _client.get(
      Uri.parse('$baseUrl/admin/dashboard/'),
      headers: _headers,
    );
    final data = _parseResponse(response);
    if (data is JsonMap) {
      if (data['metrics'] is JsonMap) {
        return Map<String, dynamic>.from(data['metrics'] as Map);
      }
      return data;
    }
    return {};
  }

  /// `GET /api/v1/admin/users/`
  Future<List<JsonMap>> getUsers() async {
    final response = await _client.get(
      Uri.parse('$baseUrl/admin/users/'),
      headers: _headers,
    );
    final data = _parseResponse(response);
    if (data is List) {
      return List<JsonMap>.from(data);
    } else if (data is Map) {
      final list = data['data'] ?? data['results'];
      if (list is List) {
        return List<JsonMap>.from(list);
      }
    }
    return [];
  }

  /// `DELETE /api/v1/admin/users/<user_id>/`
  Future<void> deleteUser(int userId) async {
    final response = await _client.delete(
      Uri.parse('$baseUrl/admin/users/$userId/'),
      headers: _headers,
    );
    _parseResponse(response);
  }

  /// `GET /api/v1/admin/faq/`
  Future<List<JsonMap>> getFaqs() async {
    final response = await _client.get(
      Uri.parse('$baseUrl/admin/faq/'),
      headers: _headers,
    );
    final data = _parseResponse(response);
    if (data is List) {
      return List<JsonMap>.from(data);
    } else if (data is Map) {
      final list = data['data'] ?? data['results'];
      if (list is List) {
        return List<JsonMap>.from(list);
      }
    }
    return [];
  }

  /// `POST /api/v1/admin/faq/`
  Future<JsonMap> createFaq({
    required String question,
    required String answer,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/admin/faq/'),
      headers: _headers,
      body: jsonEncode({
        'question': question,
        'answer': answer,
      }),
    );
    final data = _parseResponse(response);
    return data is JsonMap ? data : {};
  }

  /// `PUT /api/v1/admin/faq/<faq_id>/`
  Future<JsonMap> updateFaq({
    required dynamic faqId,
    required String question,
    required String answer,
    required bool isActive,
  }) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/admin/faq/$faqId/'),
      headers: _headers,
      body: jsonEncode({
        'question': question,
        'answer': answer,
        'is_active': isActive,
      }),
    );
    final data = _parseResponse(response);
    return data is JsonMap ? data : {};
  }

  /// `DELETE /api/v1/admin/faq/<faq_id>/`
  Future<void> deleteFaq(dynamic faqId) async {
    final response = await _client.delete(
      Uri.parse('$baseUrl/admin/faq/$faqId/'),
      headers: _headers,
    );
    _parseResponse(response);
  }
}