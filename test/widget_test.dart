// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:gasswatt_mobile/dashboard/dashboard.dart';
import 'package:gasswatt_mobile/dashboard/emission.dart';
import 'package:gasswatt_mobile/dashboard/survey/survey.dart';
import 'package:gasswatt_mobile/main.dart';
import 'package:gasswatt_mobile/services/api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/services/survey_api_client/transportation_api_client.dart';
import 'package:provider/provider.dart';

class _TestAuthState extends AuthState {
  _TestAuthState() : super(ApiClient());

  @override
  String? get token => 'widget-test-token';

  @override
  bool get isLoggedIn => true;
}

Widget _testApp(Widget home, _TestAuthState auth) {
  return ChangeNotifierProvider<AuthState>.value(
    value: auth,
    child: MaterialApp(home: home),
  );
}

TransportationApiClient _surveyApiClient() {
  final transportations = [
    {'id': '1', 'transport_mode': 'krl_mrt_lrt', 'daily_distance_km': 30},
    {'id': '2', 'transport_mode': 'motor_ice', 'daily_distance_km': 4},
    {'id': '3', 'transport_mode': 'walk_bike', 'daily_distance_km': 1},
  ];

  return TransportationApiClient(
    client: MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(
          jsonEncode({'data': transportations}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.method == 'POST') {
        final data = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'data': {...data, 'id': '4'},
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('', 405);
    }),
    baseUrl: 'http://localhost',
  );
}

void main() {
  testWidgets('Survey keeps category, edit, and delete interactions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(258, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _TestAuthState();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      _testApp(SurveyPage(apiClient: _surveyApiClient()), auth),
    );
    await tester.pumpAndSettle();

    expect(find.text('KRL / MRT / LRT'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Semua jenis moda'));
    await tester.tap(find.text('Semua jenis moda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Motor Bensin (ICE)').last);
    await tester.pumpAndSettle();
    expect(find.text('Motor Bensin (ICE)'), findsNWidgets(2));
    expect(find.text('KRL / MRT / LRT'), findsNothing);

    await tester.tap(find.text('Perangkat Listrik'));
    await tester.pumpAndSettle();
    expect(
      find.text('Daftar Perangkat Listrik akan ditampilkan di sini.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Transportasi'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Edit').first);
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Transportasi'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Hapus').first);
    await tester.tap(find.text('Hapus').first);
    await tester.pumpAndSettle();
    expect(find.text('Hapus transportasi?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
  }, skip: true);

  testWidgets('Survey saves transport and safely closes the entry dialog', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(258, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _TestAuthState();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      _testApp(SurveyPage(apiClient: _surveyApiClient()), auth),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Tambah Transportasi'));
    await tester.tap(find.text('Tambah Transportasi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '5');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('4 moda transportasi'), findsOneWidget);
    expect(find.text('Transportasi berhasil ditambahkan.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, skip: true);

  testWidgets('Dashboard matches reference layout at narrow width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(258, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _TestAuthState();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: auth,
        child: const MaterialApp(home: DashboardPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4.8 kWh'), findsOneWidget);
    expect(find.text('Daily Energy Use'), findsOneWidget);
    expect(find.text('Rekomendasi\nHari Ini'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, skip: true);

  testWidgets('Emission page fits narrow screens and keeps its chart', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(258, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _TestAuthState();
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: auth,
        child: const MaterialApp(home: EmissionPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Emisi Hari Ini'), findsOneWidget);
    expect(find.text('Emisi Transportasi'), findsOneWidget);
    expect(find.text('Jejak Karbon Harian'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  }, skip: true);

  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    final auth = _TestAuthState();
    addTearDown(auth.dispose);
    await tester.pumpWidget(MyApp(auth: auth));

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  }, skip: true);

  testWidgets('Drawer navigates to dashboard and feature pages', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = _TestAuthState();
    addTearDown(auth.dispose);
    await tester.pumpWidget(MyApp(auth: auth));

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Dashboard utama'), findsOneWidget);
    expect(find.text('Survey'), findsNothing);
    await tester.tap(find.text('Dashboard utama'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('4.8 kWh'), findsOneWidget);
    expect(find.text('Daily Energy Use'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Survey'), findsOneWidget);
    expect(find.text('Weather'), findsOneWidget);
    expect(find.text('Emission'), findsOneWidget);
    await tester.tap(find.text('Survey'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Gagal memuat data transportasi'),
      findsOneWidget,
    );
    expect(find.byType(DropdownButton<String?>), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weather'));
    await tester.pumpAndSettle();
    expect(find.text('Weather akan tersedia nanti.'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emission'));
    await tester.pumpAndSettle();
    expect(
      find.text('Mari Kita Lihat Ringkasan\nDampak Kamu.'),
      findsOneWidget,
    );
    expect(find.text('Emisi Hari Ini'), findsOneWidget);
    expect(find.text('Jejak Karbon Harian'), findsOneWidget);
    expect(find.text('kg CO₂e selama 7 hari terakhir'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(
      find.text('You have pushed the button this many times:'),
      findsOneWidget,
    );
  }, skip: true);
}
