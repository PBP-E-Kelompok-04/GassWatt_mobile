import 'dart:convert';

import 'package:gasswatt_mobile/config.dart';
import 'package:http/http.dart' as http;

/// Thrown when the API returns a non-2xx status code.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message, {this.body = ''});

  final int statusCode;
  final String message; // short text, safe to show in the UI
  final String body;

  /// Per-field errors, e.g. {'email': 'Email sudah dipakai.'}.
  /// Per-field errors, e.g. {'email': 'Email sudah dipakai.'}.
  Map<String, String> get fieldErrors {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map) return {};
      final hasErrorsMap = decoded['errors'] is Map;
      final source = hasErrorsMap ? decoded['errors'] as Map : decoded;
      const skip = {'detail', 'message', 'non_field_errors', '__all__'};
      return {
        for (final e in source.entries)
          if (!skip.contains(e.key) &&
              (hasErrorsMap ? e.value != null : e.value is List))
            e.key.toString(): e.value is List && (e.value as List).isNotEmpty
                ? (e.value as List).first.toString()
                : e.value.toString(),
      };
    } catch (_) {
      return {};
    }
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// What the server returns after a successful login.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.isAdmin,
    this.username,
    this.pfp,
  });

  final String token;
  final bool isAdmin;
  final String? username;
  final String? pfp;
}

/// HTTP client for the GassWatt Django REST API (auth and account endpoints).
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? apiUrl;

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  static const _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
  };

  Future<AuthSession> obtainToken(String identifier, String password) async {
    final response = await _client.post(
      _uri('/sessions/'),
      headers: _jsonHeaders, // no Authorization: a stale token would cause 401
      body: jsonEncode({'identifier': identifier, 'password': password}),
    );
    _ensureSuccess(response);

    final decoded =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final token = decoded['token'];
    if (token is! String) {
      throw ApiException(
        response.statusCode,
        'Server belum mengirim token. Perbarui backend.',
        body: response.body,
      );
    }
    final user = decoded['user'];
    return AuthSession(
      token: token,
      username: user is Map ? user['username']?.toString() : null,
      pfp: user is Map ? user['pfp']?.toString() : null,
      isAdmin:
          (user is Map &&
              (user['is_staff'] == true || user['is_superuser'] == true)) ||
          (decoded['redirect_url']?.toString().contains('admin') ?? false),
    );
  }

  Future<void> register(
    String username,
    String email,
    String password,
    String confirmPassword,
  ) async {
    final response = await _client.post(
      _uri('/users/'),
      headers: _jsonHeaders,
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
      }),
    );
    _ensureSuccess(response);
  }

  Future<void> logout({required String token}) async {
    final response = await _client.delete(
      _uri('/sessions/'),
      headers: {'Accept': 'application/json', 'Authorization': 'Token $token'},
    );
    _ensureSuccess(response);
  }

  /// GET /users/me/
  Future<Map<String, dynamic>> getMe({required String token}) async {
    final response = await _client.get(
      _uri('/users/me/'),
      headers: _authHeaders(token),
    );
    _ensureSuccess(response);
    final decoded = _decodeMap(response);
    return decoded['user'] as Map<String, dynamic>;
  }

  /// PATCH /users/me/ and returns the saved username.
  Future<String> updateUsername(
    String username, {
    required String token,
  }) async {
    final response = await _client.patch(
      _uri('/users/me/'),
      headers: _authHeaders(token),
      body: jsonEncode({'username': username}),
    );
    _ensureSuccess(response);
    return _decodeMap(response)['username']?.toString() ?? username;
  }

  /// PUT /users/me/password/ and returns the replacement token.
  Future<String> changePassword(
    String oldPassword,
    String newPassword,
    String confirmPassword, {
    required String token,
  }) async {
    final response = await _client.put(
      _uri('/users/me/password/'),
      headers: _authHeaders(token),
      body: jsonEncode({
        'old_password': oldPassword,
        'new_password1': newPassword,
        'new_password2': confirmPassword,
      }),
    );
    _ensureSuccess(response);
    return _decodeMap(response)['token'] as String;
  }

  /// PATCH /users/me/ (multipart) and returns the new avatar URL.
  Future<String?> uploadAvatar(
    List<int> bytes,
    String filename, {
    required String token,
  }) async {
    final request = http.MultipartRequest('PATCH', _uri('/users/me/'))
      ..headers['Accept'] = 'application/json'
      ..headers['Authorization'] = 'Token $token'
      ..files.add(
        http.MultipartFile.fromBytes(
          'pfp',
          bytes,
          filename: filename,
        ),
      );

    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);
    _ensureSuccess(response);
    return _decodeMap(response)['url']?.toString();
  }

  /// DELETE /users/me/ with password confirmation.
  Future<void> deleteAccount(
    String password, {
    required String token,
  }) async {
    final response = await _client.delete(
      _uri('/users/me/'),
      headers: _authHeaders(token),
      body: jsonEncode({'password': password}),
    );
    _ensureSuccess(response);
  }
  Map<String, String> _authHeaders(String token) => {
    ..._jsonHeaders,
    'Authorization': 'Token $token',
  };

  Map<String, dynamic> _decodeMap(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw ApiException(
      response.statusCode,
      _extractMessage(response),
      body: response.body,
    );
  }

  /// Turns a DRF error body into one short line.
  String _extractMessage(http.Response response) {
    final fallback = 'Request failed (${response.statusCode})';
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic> && decoded.isNotEmpty) {
        for (final key in const ['detail', 'message']) {
          final v = decoded[key];
          if (v is String && v.isNotEmpty) return v;
        }

        final hasErrorsMap = decoded['errors'] is Map;
        final errors = hasErrorsMap ? decoded['errors'] as Map : decoded;
        String text(dynamic v) =>
            v is List && v.isNotEmpty ? v.first.toString() : v.toString();

        for (final key in const ['non_field_errors', '__all__']) {
          if (errors[key] != null) return text(errors[key]);
        }
        for (final e in errors.entries) {
          if (hasErrorsMap || e.value is List) {
            return '${e.key}: ${text(e.value)}';
          }
        }
      }
    } catch (_) {
      // Body wasn't JSON (e.g. an HTML error page); use the fallback.
    }
    return fallback;
  }
}
