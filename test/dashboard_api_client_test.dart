import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:gasswatt_mobile/services/dashboard_api_client.dart';

void main() {
  test('sends the supplied auth token for dashboard requests', () async {
    final requests = <http.Request>[];
    final apiClient = DashboardApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        requests.add(request);
        final data = request.url.path.endsWith('/weekly/')
            ? <String, dynamic>{}
            : <String>[];
        return http.Response(
          jsonEncode({'data': data}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await apiClient.getWeeklyTarget(token: 'session-token');
    await apiClient.getRecommendations(token: 'session-token');

    expect(requests, hasLength(2));
    expect(
      requests.map((request) => request.headers['Authorization']),
      everyElement('Token session-token'),
    );
  });
}
