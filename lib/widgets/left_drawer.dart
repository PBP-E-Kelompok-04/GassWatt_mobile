import 'package:flutter/material.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key, this.showFeatures = false});

  final bool showFeatures;

  static const _homeDestinations = [
  ('Home', Icons.home_outlined, '/home'),
  ('Dashboard utama', Icons.dashboard_outlined, '/dashboard'),
  ('Admin Dashboard', Icons.admin_panel_settings_outlined, '/admin-dashboard'),
  ('Login', Icons.login, '/login'),
  ('Register', Icons.person_add_outlined, '/register'),
];

static const _dashboardDestinations = [
  ..._homeDestinations,
  ('Survey', Icons.assignment_outlined, '/survey'),
  ('Weather', Icons.wb_cloudy_outlined, '/weather'),
  ('Emission', Icons.eco_outlined, '/emission'),
  ('Profile', Icons.person_outline, '/profile'),
];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.indigo),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
          for (final (title, icon, route)
              in showFeatures ? _dashboardDestinations : _homeDestinations)
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              onTap: () => Navigator.pushReplacementNamed(context, route),
            ),
        ],
      ),
    );
  }
}
