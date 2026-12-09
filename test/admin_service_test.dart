import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/services/admin_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AdminService API Tests', () {
    test(
      'getDashboardSummary mengirimkan Token header dan mem-parse JSON',
      () async {
        final mockClient = MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/v1/admin/dashboard/');
          expect(request.headers['Authorization'], 'Token test-admin-token');
          expect(request.headers['Accept'], 'application/json');

          return http.Response(
            jsonEncode({
              'total_users': 12,
              'total_emission': 45.5,
              'category_breakdown': {
                'listrik': 25.0,
                'transport': 15.5,
                'reusable': 5.0,
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        });

        final service = AdminService(
          token: 'test-admin-token',
          client: mockClient,
        );
        final result = await service.getDashboardSummary();

        expect(result['total_users'], 12);
        expect(result['total_emission'], 45.5);
      },
    );

    test('getUsers mem-parse daftar user dari response', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/admin/users/');

        return http.Response(
          jsonEncode([
            {'id': 1, 'username': 'sofie', 'is_staff': true},
            {'id': 2, 'username': 'arya', 'is_staff': false},
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = AdminService(token: 'admin-token', client: mockClient);
      final users = await service.getUsers();

      expect(users, hasLength(2));
      expect(users.first['username'], 'sofie');
    });

    test('CRUD FAQ (getFaqs, createFaq, updateFaq, deleteFaq) berjalan sesuai HTTP method', () async {
      final mockClient = MockClient((request) async {
        if (request.method == 'GET' &&
            request.url.path == '/api/v1/admin/faq/') {
          return http.Response(
            jsonEncode([
              {
                'id': 1,
                'question': 'Apa itu GassWatt?',
                'answer': 'Aplikasi pelacak jejak karbon.',
                'is_active': true,
              },
            ]),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.method == 'POST' &&
            request.url.path == '/api/v1/admin/faq/') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['question'], 'Cara hitung emisi?');
          expect(body['answer'], 'Pilih kategori aktivitas lalu simpan.');

          return http.Response(
            jsonEncode({
              'id': 2,
              'question': body['question'],
              'answer': body['answer'],
              'is_active': true,
            }),
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if ((request.method == 'PUT' || request.method == 'PATCH') &&
            request.url.path == '/api/v1/admin/faq/2/') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'id': 2,
              'question': body['question'],
              'answer': body['answer'],
              'is_active': body['is_active'],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.method == 'DELETE' &&
            request.url.path == '/api/v1/admin/faq/2/') {
          return http.Response('', 204);
        }

        return http.Response('Not Found', 404);
      });

      final service = AdminService(token: 'admin-token', client: mockClient);

      final faqs = await service.getFaqs();
      expect(faqs, hasLength(1));
      expect(faqs.first['question'], 'Apa itu GassWatt?');

      final created = await service.createFaq(
        question: 'Cara hitung emisi?',
        answer: 'Pilih kategori aktivitas lalu simpan.',
      );
      expect(created['id'], 2);

      final updated = await service.updateFaq(
        faqId: 2,
        question: 'Cara hitung emisi?',
        answer: 'Jawaban diperbarui.',
        isActive: false,
      );
      expect(updated['is_active'], false);

      await service.deleteFaq(2);
    });

    test('melempar AdminApiException untuk status 401, 403, dan 400', () async {
      final unauthorizedClient = MockClient(
        (_) async => http.Response('{"detail": "Invalid token."}', 401),
      );
      final forbiddenClient = MockClient(
        (_) async => http.Response('{"detail": "Forbidden."}', 403),
      );
      final badRequestClient = MockClient(
        (_) async => http.Response('{"error": "Pertanyaan tidak valid"}', 400),
      );

      expect(
        () => AdminService(client: unauthorizedClient).getDashboardSummary(),
        throwsA(
          isA<AdminApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having(
                (e) => e.message,
                'message',
                'Sesi berakhir atau belum login. Silakan login kembali.',
              ),
        ),
      );

      expect(
        () => AdminService(token: 'user', client: forbiddenClient).getUsers(),
        throwsA(
          isA<AdminApiException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having(
                (e) => e.message,
                'message',
                'Akses ditolak. Halaman ini khusus untuk Admin.',
              ),
        ),
      );

      expect(
        () => AdminService(
          token: 'admin',
          client: badRequestClient,
        ).createFaq(question: '', answer: ''),
        throwsA(
          isA<AdminApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.message, 'message', 'Pertanyaan tidak valid'),
        ),
      );
    });
  });
}
