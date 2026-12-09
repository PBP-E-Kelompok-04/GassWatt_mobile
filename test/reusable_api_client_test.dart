import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/models/reusable_item.dart';
import 'package:gasswatt_mobile/services/survey_api_client/reusable_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  test('sends the supplied auth token for reusable CRUD requests', () async {
    final requests = <http.Request>[];
    final apiClient = ReusableApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        if (request.method == 'GET') return _json({'data': []});
        return _json({
          'data': {'id': 'item-1'},
        });
      }),
    );
    const item = ReusableItemSurvey(
      id: 'item-1',
      itemType: 'botol_minum',
      quantity: 1,
      usesPerWeek: 7,
    );

    await apiClient.getItems(token: 'session-token');
    await apiClient.create(item, token: 'session-token');
    await apiClient.update('item-1', item, token: 'session-token');
    await apiClient.delete('item-1', token: 'session-token');

    expect(requests, hasLength(4));
    expect(
      requests.map((r) => r.headers['Authorization']),
      everyElement('Token session-token'),
    );
  });

  test('parses the JSON list from the Django response', () async {
    final apiClient = ReusableApiClient(
      baseUrl: 'https://example.test',
      client: MockClient(
        (_) async => _json({
          'status': 'success',
          'data': [
            {
              'id': 'abc',
              'item_type': 'tote_bag',
              'quantity': 2,
              'uses_per_week': 5,
              'notes': 'dari kampus',
              'daily_emission_co2': '0.123',
            },
          ],
        }),
      ),
    );

    final items = await apiClient.getItems(token: 't');

    expect(items, hasLength(1));
    expect(items.first.label, 'Tote Bag');
    expect(items.first.quantity, 2);
    expect(items.first.usesPerWeek, 5);
    expect(items.first.dailyEmissionCo2, closeTo(0.123, 1e-9));
  });
}
