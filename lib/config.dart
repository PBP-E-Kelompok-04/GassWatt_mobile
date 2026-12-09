import 'package:flutter/foundation.dart';

const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: kIsWeb ? 'http://127.0.0.1:8000' : 'http://10.0.2.2:8000',
);
const String baseUrl = 'http://localhost:8000';
const String apiUrl = '$baseUrl/api/v1';
