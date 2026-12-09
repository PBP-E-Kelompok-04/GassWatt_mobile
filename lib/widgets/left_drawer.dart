import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key});

  static const _guestDestinations = [
    ('Home', Icons.home_outlined, '/home'),
    ('Login', Icons.login, '/login'),
    ('Register', Icons.person_add_outlined, '/register'),
  ];

  static const _userDestinations = [
    ('Home', Icons.home_outlined, '/home'),
    ('Dashboard utama', Icons.dashboard_outlined, '/dashboard'),
    ('Survey', Icons.assignment_outlined, '/survey'),
    ('Weather', Icons.wb_cloudy_outlined, '/weather'),
    ('Emission', Icons.eco_outlined, '/emission'),
    ('Profile', Icons.person_outline, '/profile'),
  ];

  static const _adminDestination = (
    'Admin Dashboard',
    Icons.admin_panel_settings_outlined,
    '/admin-dashboard',
  );

  Future<void> _logout(BuildContext context, AuthState auth) async {
    final navigator = Navigator.of(context);
    navigator.pop(); // close the drawer
    await auth.logout();
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();

    final destinations = auth.isLoggedIn
        ? [
            ..._userDestinations,
            if (auth.isAdmin) _adminDestination,
          ]
        : _guestDestinations;

    return Drawer(
      child: ListView(
        children: [
          if (auth.isLoggedIn)
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF073F31),
              ),
              child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, '/profile');
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFF133C2B),
                      backgroundImage: auth.avatarUrl == null
                          ? null
                          : NetworkImage(auth.avatarUrl!),
                      child: auth.avatarUrl == null
                          ? const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 30,
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            auth.username ?? 'Pengguna',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Lihat Profil',
                            style: TextStyle(
                              color: Color(0xFFB5CEC2),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF073F31)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'GassWatt',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Navigasi aplikasi',
                    style: TextStyle(fontSize: 15, color: Colors.white),
                  ),
                ],
              ),
            ),
          for (final (title, icon, route) in destinations)
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              onTap: () => Navigator.pushReplacementNamed(context, route),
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