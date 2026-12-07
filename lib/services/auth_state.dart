import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:gasswatt_mobile/config.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

typedef Json = Map<String, dynamic>;

/// Holds the API token and wraps every request to the Django API.
///
/// Paths are relative to [apiUrl], e.g. `auth.get('/transportations/')`.
/// Every call returns a decoded JSON map with two extra keys:
///   `_status` - the HTTP status code
///   `ok`      - copied from the body if present, else `status < 400`
class AuthService extends ChangeNotifier {
  static const _tokenKey = 'auth_token';
  static const _adminKey = 'auth_is_admin';
  static const _usernameKey = 'auth_username';

  String? _token;
  bool _isAdmin = false;
  String? _username;

  bool get loggedIn => _token != null;
  bool get isAdmin => _isAdmin;
  String? get username => _username;

  /// Call once before runApp so users stay logged in after a restart.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _isAdmin = prefs.getBool(_adminKey) ?? false;
    _username = prefs.getString(_usernameKey);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token == null) {
      await prefs.remove(_tokenKey);
      await prefs.remove(_adminKey);
      await prefs.remove(_usernameKey);
    } else {
      await prefs.setString(_tokenKey, _token!);
      await prefs.setBool(_adminKey, _isAdmin);
      if (_username != null) await prefs.setString(_usernameKey, _username!);
    }
  }

  Future<void> _clear() async {
    _token = null;
    _isAdmin = false;
    _username = null;
    await _persist();
    notifyListeners();
  }

  /// Use after the server rotates the token (e.g. password change).
  Future<void> saveToken(String token) async {
    _token = token;
    await _persist();
    notifyListeners();
  }

  Map<String, String> _headers({bool auth = true}) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (auth && _token != null) 'Authorization': 'Token $_token',
      };

  Json _decode(http.Response r) {
    Json out;
    if (r.body.isEmpty) {
      out = {};
    } else {
      try {
        final d = jsonDecode(utf8.decode(r.bodyBytes));
        out = d is Map<String, dynamic> ? d : {'data': d};
      } catch (_) {
        out = {'detail': 'Respons server tidak valid.'};
      }
    }
    out['_status'] = r.statusCode;
    out.putIfAbsent('ok', () => r.statusCode < 400);
    return out;
  }

  Future<Json> _send(
    String method,
    String path, {
    Object? body,
    bool auth = true,
  }) async {
    final uri = Uri.parse('$apiUrl$path');
    final headers = _headers(auth: auth);
    final encoded = body == null ? null : jsonEncode(body);

    final r = switch (method) {
      'GET' => await http.get(uri, headers: headers),
      'POST' => await http.post(uri, headers: headers, body: encoded),
      'PUT' => await http.put(uri, headers: headers, body: encoded),
      'PATCH' => await http.patch(uri, headers: headers, body: encoded),
      'DELETE' => await http.delete(uri, headers: headers, body: encoded),
      _ => throw ArgumentError('Unsupported method: $method'),
    };

    final result = _decode(r);
    // Token expired or revoked: drop it so the UI can send the user to login.
    if (r.statusCode == 401 && auth && _token != null) await _clear();
    return result;
  }

  Future<Json> get(String path) => _send('GET', path);
  Future<Json> post(String path, Json body) => _send('POST', path, body: body);
  Future<Json> put(String path, Json body) => _send('PUT', path, body: body);
  Future<Json> patch(String path, Json body) =>
      _send('PATCH', path, body: body);
  Future<Json> delete(String path, [Json? body]) =>
      _send('DELETE', path, body: body);

  // ---- auth endpoints ----

  Future<Json> login(String identifier, String password) async {
    // No Authorization header here: a stale token would make DRF answer 401
    // even though this endpoint is open to everyone.
    final r = await _send(
      'POST',
      '/sessions/',
      body: {'identifier': identifier, 'password': password},
      auth: false,
    );

    if (r['ok'] == true) {
      final token = r['token'];
      if (token is! String) {
        r['ok'] = false;
        r['detail'] = 'Server belum mengirim token. Perbarui backend.';
        return r;
      }
      final user = r['user'];
      _token = token;
      _username = user is Map ? user['username']?.toString() : null;
      _isAdmin = (user is Map &&
              (user['is_staff'] == true || user['is_superuser'] == true)) ||
          (r['redirect_url']?.toString().contains('admin') ?? false);
      await _persist();
      notifyListeners();
    }
    return r;
  }

  Future<Json> register(
    String username,
    String email,
    String password,
    String confirmPassword,
  ) =>
      _send(
        'POST',
        '/users/',
        body: {
          'username': username,
          'email': email,
          'password': password,
          'confirm_password': confirmPassword,
        },
        auth: false,
      );

  Future<void> logout() async {
    try {
      await _send('DELETE', '/sessions/');
    } catch (_) {
      // Offline: still log out locally.
    }
    await _clear();
  }
}
