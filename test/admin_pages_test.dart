import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/admin/admin_dashboard.dart';
import 'package:gasswatt_mobile/admin/admin_faq_page.dart';
import 'package:gasswatt_mobile/admin/admin_users_page.dart';
import 'package:gasswatt_mobile/services/admin_service.dart';
import 'package:gasswatt_mobile/services/api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

AdminService _createMockAdminService() {
  final mockClient = MockClient((request) async {
    final path = request.url.path;

    if (path.contains('/api/v1/admin/dashboard')) {
      return http.Response(
        jsonEncode({
          'total_users': 24,
          'active_users': 18,
          'total_activities': 95,
          'total_emission': 142.5,
          'category_breakdown': {
            'listrik': 80.0,
            'transport': 42.5,
            'reusable': 20.0,
          },
          'daily_trends': [
            {'label': 'Sen', 'count': 4},
            {'label': 'Sel', 'count': 7},
          ],
          'monthly_trends': [
            {'label': 'Jan', 'count': 15},
            {'label': 'Feb', 'count': 24},
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    if (path.contains('/api/v1/admin/users')) {
      return http.Response(
        jsonEncode([
          {
            'id': 1,
            'username': 'sofie_admin',
            'email': 'sofie@gasswatt.id',
            'is_staff': true,
            'is_active': true,
          },
          {
            'id': 2,
            'username': 'arya_user',
            'email': 'arya@gasswatt.id',
            'is_staff': false,
            'is_active': true,
          },
        ]),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    if (path.contains('/api/v1/admin/faq')) {
      if (request.method == 'POST') {
        return http.Response(
          jsonEncode({
            'id': 99,
            'question': 'Pertanyaan Baru',
            'answer': 'Jawaban Baru',
            'is_active': true,
          }),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response(
        jsonEncode([
          {
            'id': 1,
            'question': 'Apa itu GassWatt?',
            'answer': 'Aplikasi pelacak emisi karbon harian.',
            'is_active': true,
          },
          {
            'id': 2,
            'question': 'Bagaimana cara mencatat listrik?',
            'answer': 'Buka menu Perangkat Listrik lalu isi daya dan durasi.',
            'is_active': true,
          },
        ]),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }

    return http.Response('{}', 200);
  });

  return AdminService(token: 'test-token', client: mockClient);
}

Widget _wrapWithProviders(Widget child, {Map<String, WidgetBuilder>? routes}) {
  return ChangeNotifierProvider<AuthState>(
    create: (_) => AuthState(ApiClient()),
    child: MaterialApp(home: child, routes: routes ?? const {}),
  );
}

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Admin Pages Widget & Coverage Tests', () {
    testWidgets('AdminDashboardPage merender ringkasan statistik dan grafik', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrapWithProviders(
          AdminDashboardPage(adminService: _createMockAdminService()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kategori Emisi Terbesar'), findsOneWidget);
      expect(find.text('Statistik Tren Pengguna & Aktivitas'), findsOneWidget);
    });

    testWidgets(
      'AdminFaqPage merender daftar FAQ, expand jawaban, buka dialog, dan navigasi ke /faq',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        bool navigatedToFaq = false;

        await tester.pumpWidget(
          _wrapWithProviders(
            AdminFaqPage(adminService: _createMockAdminService()),
            routes: {
              '/faq': (_) {
                navigatedToFaq = true;
                return const Scaffold(body: Text('Halaman FAQ Publik'));
              },
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Apa itu GassWatt?'), findsOneWidget);
        expect(find.text('Lihat Halaman FAQ'), findsOneWidget);

        await tester.tap(find.text('Apa itu GassWatt?'));
        await tester.pumpAndSettle();
        expect(
          find.text('Aplikasi pelacak emisi karbon harian.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Tambah FAQ Baru'));
        await tester.pumpAndSettle();
        expect(find.text('Pertanyaan'), findsOneWidget);
        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lihat Halaman FAQ'));
        await tester.pumpAndSettle();
        expect(navigatedToFaq, isTrue);
      },
    );

    testWidgets('AdminUsersPage merender daftar pengguna', (tester) async {
      tester.view.physicalSize = const Size(1280, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrapWithProviders(
          AdminUsersPage(adminService: _createMockAdminService()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('sofie'), findsWidgets);
    });
  });
}
