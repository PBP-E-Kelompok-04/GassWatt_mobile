import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/services/emission_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('sends the supplied auth token for emission requests', () async {
    final requests = <http.Request>[];
    final apiClient = EmissionApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode({'data': <String, dynamic>{}}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await apiClient.getEmissionDashboard(token: 'session-token');
    await apiClient.getEmissionChart(token: 'session-token');

    expect(requests, hasLength(2));
    expect(
      requests.map((request) => request.headers['Authorization']),
      everyElement('Token session-token'),
    );
  });
}
