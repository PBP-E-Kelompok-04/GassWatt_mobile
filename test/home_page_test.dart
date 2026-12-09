import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasswatt_mobile/home_page.dart';
import 'package:gasswatt_mobile/main.dart';
import 'package:gasswatt_mobile/services/api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

class _TestAuthState extends AuthState {
  _TestAuthState({required this.loggedIn, this.admin = false})
    : super(ApiClient());

  final bool loggedIn;
  final bool admin;

  @override
  String? get token => loggedIn ? 'widget-test-token' : null;

  @override
  bool get isLoggedIn => loggedIn;

  @override
  bool get isAdmin => admin;
}

void main() {
  testWidgets('Mulai Sekarang navigates to the login page', (
    WidgetTester tester,
  ) async {
    final auth = _TestAuthState(loggedIn: false);
    addTearDown(auth.dispose);

    await tester.pumpWidget(MyApp(auth: auth));
    await tester.ensureVisible(find.text('Mulai Sekarang'));
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('Mulai Sekarang navigates to dashboard when logged in', (
    WidgetTester tester,
  ) async {
    final auth = _TestAuthState(loggedIn: true);
    addTearDown(auth.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: auth,
        child: MaterialApp(
          home: const MyHomePage(title: 'GassWatt'),
          routes: {
            '/login': (_) => const Scaffold(body: Text('Login destination')),
            '/dashboard': (_) =>
                const Scaffold(body: Text('Dashboard destination')),
          },
        ),
      ),
    );
    await tester.ensureVisible(find.text('Mulai Sekarang'));
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard destination'), findsOneWidget);
    expect(find.text('Login destination'), findsNothing);
  });

  testWidgets('Mulai Sekarang navigates admins to admin dashboard', (
    WidgetTester tester,
  ) async {
    final auth = _TestAuthState(loggedIn: true, admin: true);
    addTearDown(auth.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: auth,
        child: MaterialApp(
          home: const MyHomePage(title: 'GassWatt'),
          routes: {
            '/login': (_) => const Scaffold(body: Text('Login destination')),
            '/dashboard': (_) =>
                const Scaffold(body: Text('Dashboard destination')),
            '/admin-dashboard': (_) =>
                const Scaffold(body: Text('Admin dashboard destination')),
          },
        ),
      ),
    );
    await tester.ensureVisible(find.text('Mulai Sekarang'));
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Admin dashboard destination'), findsOneWidget);
    expect(find.text('Dashboard destination'), findsNothing);
  });
}
