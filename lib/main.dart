import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/dashboard/dashboard.dart';
import 'package:gasswatt_mobile/dashboard/emission.dart';
import 'package:gasswatt_mobile/dashboard/survey.dart';
import 'package:gasswatt_mobile/dashboard/weather.dart';
import 'package:gasswatt_mobile/home_page.dart';
import 'package:gasswatt_mobile/admin/admin_dashboard.dart';
import 'package:gasswatt_mobile/auth/login.dart';
import 'package:gasswatt_mobile/auth/register.dart';
import 'package:gasswatt_mobile/dashboard/profile.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';



void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return Provider<CookieRequest>(
      create: (_) => CookieRequest(),
      child : MaterialApp(
        title: 'GassWatt',
        theme: ThemeData(
          // This is the theme of your application.
          //
          // TRY THIS: Try running your application with "flutter run". You'll see
          // the application has a purple toolbar. Then, without quitting the app,
          // try changing the seedColor in the colorScheme below to Colors.green
          // and then invoke "hot reload" (save your changes or press the "hot
          // reload" button in a Flutter-supported IDE, or press "r" if you used
          // the command line to start the app).
          //
          // Notice that the counter didn't reset back to zero; the application
          // state is not lost during the reload. To reset the state, use hot
          // restart instead.
          //
          // This works for code too, not just values: Most code changes can be
          // tested with just a hot reload.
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
        },
        home: const MyHomePage(title: 'GassWatt'),
      )
    );
  }
}
