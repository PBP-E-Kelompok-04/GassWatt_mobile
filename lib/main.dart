import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/admin/admin_dashboard.dart';
import 'package:gasswatt_mobile/admin/admin_faq_page.dart';
import 'package:gasswatt_mobile/admin/admin_users_page.dart';
import 'package:gasswatt_mobile/services/api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/services/require_auth.dart';
import 'package:gasswatt_mobile/services/weather_api_client.dart';
import 'package:gasswatt_mobile/services/survey_api_client/electricity_api_client.dart';
import 'package:gasswatt_mobile/auth/login.dart';
import 'package:gasswatt_mobile/auth/register.dart';
import 'package:gasswatt_mobile/dashboard/dashboard.dart';
import 'package:gasswatt_mobile/dashboard/emission.dart';
import 'package:gasswatt_mobile/dashboard/profile.dart';
import 'package:gasswatt_mobile/dashboard/survey/survey.dart';
import 'package:gasswatt_mobile/dashboard/weather.dart';
import 'package:gasswatt_mobile/public/about.dart';
import 'package:gasswatt_mobile/public/faq.dart';
import 'package:gasswatt_mobile/home_page.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthState(ApiClient());
  await auth.init(); // load the saved token before the first screen
  runApp(MyApp(auth: auth));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.auth});

  final AuthState auth;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>(
          create: (_) => ApiClient(),
        ),
        ChangeNotifierProvider<AuthState>.value(
          value: auth,
        ),
        Provider<WeatherApiClient>(
          create: (_) => WeatherApiClient(),
        ),
        Provider<ElectricityApiClient>(
          create: (_) => ElectricityApiClient(),
        ),
      ],
      child: MaterialApp(
        title: 'GassWatt',
        theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
        routes: {
          '/home': (context) => const MyHomePage(title: 'GassWatt'),
          '/about': (context) => const AboutPage(),
          '/faq': (context) => const FaqPage(),
          '/weather': (context) => const RequireAuth(child: WeatherPage()),
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(),
          '/dashboard': (context) => const RequireAuth(child: DashboardPage()),
          '/survey': (context) => const RequireAuth(child: SurveyPage()),
          '/emission': (context) => const RequireAuth(child: EmissionPage()),
          '/profile': (context) => const RequireAuth(child: ProfilePage()),
          '/admin-dashboard': (context) =>
              const RequireAuth(adminOnly: true, child: AdminDashboardPage()),
          '/admin-users': (context) =>
              const RequireAuth(adminOnly: true, child: AdminUsersPage()),
          '/admin-faq': (context) =>
              const RequireAuth(adminOnly: true, child: AdminFaqPage()),
        },
        home: const MyHomePage(title: 'GassWatt'),
      ),
    );
  }
}
