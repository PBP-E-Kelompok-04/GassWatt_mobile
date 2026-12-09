import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/models/transportation.dart';
import 'package:gasswatt_mobile/services/survey_api_client/transportation_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'sends the supplied auth token for transportation CRUD requests',
    () async {
      final requests = <http.Request>[];
      final apiClient = TransportationApiClient(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          requests.add(request);
          if (request.method == 'DELETE') {
            return http.Response('', 204);
          }
          if (request.method == 'GET') {
            return http.Response(
              jsonEncode({'data': <Map<String, dynamic>>[]}),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({
              'data': {
                'id': 'transport-1',
                'transport_mode': 'walk_bike',
                'daily_distance_km': 2,
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      const transportation = TransportationSurvey(
        id: 'transport-1',
        transportMode: 'walk_bike',
        dailyDistanceKm: 2,
      );

      await apiClient.getTransportations(token: 'session-token');
      await apiClient.createTransportation(
        transportation,
        token: 'session-token',
      );
      await apiClient.updateTransportation(
        'transport-1',
        transportation,
        token: 'session-token',
      );
      await apiClient.deleteTransportation(
        'transport-1',
        token: 'session-token',
      );

      expect(requests, hasLength(4));
      expect(
        requests.map((request) => request.headers['Authorization']),
        everyElement('Token session-token'),
      );
    },
  );
}
