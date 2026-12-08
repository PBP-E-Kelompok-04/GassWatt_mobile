import 'package:flutter/foundation.dart';
import 'package:gasswatt_mobile/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the authentication token and user info for the current session.
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient);

  static const _tokenKey = 'auth_token';
  static const _adminKey = 'auth_is_admin';
  static const _usernameKey = 'auth_username';

  final ApiClient _apiClient;
  String? _token;
  bool _isAdmin = false;
  String? _username;

  String? get token => _token;
  bool get isLoggedIn => _token != null;
  bool get isAdmin => _isAdmin;
  String? get username => _username;

  /// Call once before runApp so users stay logged in after a restart.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _isAdmin = prefs.getBool(_adminKey) ?? false;
    _username = prefs.getString(_usernameKey);
  }

  Future<void> login(String identifier, String password) async {
    final session = await _apiClient.obtainToken(identifier, password);
    _token = session.token;
    _isAdmin = session.isAdmin;
    _username = session.username;
    await _persist();
    notifyListeners();
  }

  Future<void> register(
    String username,
    String email,
    String password,
    String confirmPassword,
  ) =>
      _apiClient.register(username, email, password, confirmPassword);

  Future<void> logout() async {
    final current = _token;
    if (current == null) return;

    try {
      await _apiClient.logout(token: current);
    } catch (_) {
      // Ignore server/network errors so the local session is always cleared.
    } finally {
      await _clear();
    }
  }

  String get apiBaseUrl => _apiClient.baseUrl;

  Future<Map<String, dynamic>> fetchProfile() async {
    final user = await _authorized((token) => _apiClient.getMe(token: token));
    final name = user['username']?.toString();
    if (isLoggedIn && name != null && name != _username) {
      _username = name;
      await _persist();
      notifyListeners();
    }
    return user;
  }

  Future<void> updateUsername(String username) async {
    final saved = await _authorized(
      (token) => _apiClient.updateUsername(username, token: token),
    );
    if (!isLoggedIn) return;
    _username = saved;
    await _persist();
    notifyListeners();
  }

  Future<void> changePassword(
    String oldPassword,
    String newPassword,
    String confirmPassword,
  ) async {
    final newToken = await _authorized(
      (token) => _apiClient.changePassword(
        oldPassword,
        newPassword,
        confirmPassword,
        token: token,
      ),
    );
    if (!isLoggedIn) return;
    // The server revoked the old token, so keep the new one.
    _token = newToken;
    await _persist();
    notifyListeners();
  }

  /// Runs a request with the current token and logs out locally on 401.
  Future<T> _authorized<T>(Future<T> Function(String token) request) async {
    final current = _token;
    if (current == null) {
      throw const ApiException(401, 'Sesi berakhir. Silakan login lagi.');
    }
    try {
      return await request(current);
    } on ApiException catch (e) {
      if (e.statusCode == 401 && current == _token) handleUnauthorized();
      rethrow;
    }
  }

  /// Call when any request fails with 401: the token is invalid or expired.
  void handleUnauthorized() {
    if (_token == null) return;
    _clear();
  }

  Future<void> _clear() async {
    _token = null;
    _isAdmin = false;
    _username = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_adminKey);
    await prefs.remove(_usernameKey);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, _token!);
    await prefs.setBool(_adminKey, _isAdmin);
    if (_username != null) {
      await prefs.setString(_usernameKey, _username!);
    } else {
      await prefs.remove(_usernameKey);
    }
  }
}