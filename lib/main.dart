import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/admin/admin_dashboard.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/auth/login.dart';
import 'package:gasswatt_mobile/auth/register.dart';
import 'package:gasswatt_mobile/dashboard/dashboard.dart';
import 'package:gasswatt_mobile/dashboard/emission.dart';
import 'package:gasswatt_mobile/dashboard/profile.dart';
import 'package:gasswatt_mobile/dashboard/survey.dart';
import 'package:gasswatt_mobile/dashboard/weather.dart';
import 'package:gasswatt_mobile/home_page.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthService();
  await auth.init(); // load the saved token before the first screen
  runApp(MyApp(auth: auth));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.auth});

  final AuthService auth;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthService>.value(
      value: auth,
      child: MaterialApp(
        title: 'GassWatt',
        theme: ThemeData(
          colorScheme: .fromSeed(seedColor: Colors.deepPurple),
        ),
        routes: {
          '/home': (context) => const MyHomePage(title: 'GassWatt'),
          '/dashboard': (context) => const DashboardPage(),
          '/survey': (context) => const SurveyPage(),
          '/weather': (context) => const WeatherPage(),
          '/emission': (context) => const EmissionPage(),
          '/admin-dashboard': (context) => const AdminDashboardPage(),
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(),
          '/profile': (context) => const ProfilePage(),
          '/login': (context) => const GuestOnly(child: LoginPage()),
          '/register': (context) => const GuestOnly(child: RegisterPage()),
        },
        home: const MyHomePage(title: 'GassWatt'),
      ),
    );
  }
}
