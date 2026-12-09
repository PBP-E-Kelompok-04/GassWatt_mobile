import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  static const _guestDestinations = [
    ('Home', Icons.home_outlined, '/home'),
    ('Dashboard utama', Icons.dashboard_outlined, '/dashboard'),
    ('About Us', Icons.info_outlined, '/about'),
    ('FAQ', Icons.help_outlined, '/faq'),
    ('Login', Icons.login, '/login'),
    ('Register', Icons.person_add_outlined, '/register'),
  ];

  static const _userDestinations = [
    ('Home', Icons.home_outlined, '/home'),
    ('Dashboard utama', Icons.dashboard_outlined, '/dashboard'),
    ('Survey', Icons.assignment_outlined, '/survey'),
    ('Weather', Icons.wb_cloudy_outlined, '/weather'),
    ('Emission', Icons.eco_outlined, '/emission'),
    ('About Us', Icons.info_outlined, '/about'),
    ('FAQ', Icons.help_outlined, '/faq'),
    ('Profile', Icons.person_outline, '/profile'),
  ];

  static const _adminDestinations = [
    ('Home', Icons.home_outlined, '/home'),
    (
      'Dashboard Admin',
      Icons.admin_panel_settings_outlined,
      '/admin-dashboard',
    ),
    ('Kelola Pengguna', Icons.manage_accounts_outlined, '/admin-users'),
    ('Kelola FAQ', Icons.question_answer_outlined, '/admin-faq'),
  ];

  Future<void> _logout(BuildContext context, AuthState auth) async {
    final navigator = Navigator.of(context);
    navigator.pop(); // close the drawer
    await auth.logout();
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // watch: the menu updates as soon as the user logs in or out.
    final auth = context.watch<AuthState>();
    final currentRoute = ModalRoute.of(context)?.settings.name;

    final destinations = !auth.isLoggedIn
        ? _guestDestinations
        : (auth.isAdmin ? _adminDestinations : _userDestinations);

    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: auth.isAdmin ? const Color(0xFF133C2B) : Colors.indigo,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GassWatt',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  auth.isAdmin ? 'Admin Portal' : 'Navigasi aplikasi',
                  style: const TextStyle(fontSize: 15, color: Colors.white),
                ),
              ],
            ),
          ),
          for (final (title, icon, route) in destinations)
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              selected: currentRoute == route,
              selectedColor: auth.isAdmin
                  ? const Color(0xFF133C2B)
                  : Colors.indigo,
              onTap: () {
                if (currentRoute == route) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, route);
                }
              },
            ),
          if (auth.isLoggedIn) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () => _logout(context, auth),
            ),
          ],
        ],
      ),
    );
  }
}
