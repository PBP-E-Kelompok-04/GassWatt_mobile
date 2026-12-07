import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gasswatt_mobile/config.dart';
import 'package:gasswatt_mobile/models/saved_location.dart';


class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class WeatherApiClient {
  WeatherApiClient({this.baseUrl = apiBaseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<List<SavedLocation>> searchLocations(
    String query, {
      required String token
  }) async {
    final response = await _client.get(
      _uri('/api/v1/weather/search/').replace(
        queryParameters: {'q': query},
      ),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Token $token',
      }
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final results = decoded['results'] as List<dynamic>;

    return results.map((item) => SavedLocation.fromJson(item as Map<String, dynamic>))
                  .toList();
  }

  Future<Map<String, dynamic>> getWeather(
    double latitude,
    double longitude, {
      required String token,
  }) async {
    final response = await _client.get(
      _uri('/api/v1/weather/current/').replace(
        queryParameters: {
          'lat': latitude.toString(),
          'lon': longitude.toString(),
        }
      ),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Token $token',
      }
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    return decoded;
  }

  Future<List<SavedLocation>> getSavedLocations ({
    required String token,
  }) async {
    final response = await _client.get(
      _uri('/api/v1/weather/locations/'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Token $token',
      }
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final results = decoded['results'] as List<dynamic>;

    return results.map((item) => SavedLocation.fromJson(item as Map<String, dynamic>))
                  .toList();
  }

  Future<SavedLocation> saveLocation(
    SavedLocation location, {
      required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/weather/locations/'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Token $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(location.toJson()),
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    return SavedLocation.fromJson(decoded['location'] as Map<String, dynamic>);
  }

  Future<SavedLocation> updateLocation(
    int id, String name, {
      required String token,
  }) async {
    final response = await _client.patch(
      _uri('/api/v1/weather/locations/$id/'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Token $token',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({'name': name}),
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    return SavedLocation.fromJson(decoded['location'] as Map<String, dynamic>);
  }

  Future<void> deleteLocation(
    int id, {
      required String token,
  }) async {
    final response = await _client.delete(
      _uri('/api/v1/weather/locations/$id/'),
      headers: {'Authorization': 'Token $token'},
    );

    _ensureSuccess(response);
  }

  Future<SavedLocation> activateLocation(
    int id, {
      required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/weather/locations/$id/activate/'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Token $token',
      }
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    return SavedLocation.fromJson(decoded['location'] as Map<String, dynamic>);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    throw ApiException(response.statusCode, response.body);
  }
}