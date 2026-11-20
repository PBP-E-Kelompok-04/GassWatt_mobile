import 'package:flutter/material.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key, this.showFeatures = false});

  final bool showFeatures;

  static const _homeDestinations = [
    ('Home', Icons.home_outlined, '/home'),
    ('Dashboard utama', Icons.dashboard_outlined, '/dashboard'),
    ('About Us', Icons.info_outlined, '/about'),
    ('FAQ', Icons.help_outlined, '/faq'),
  ];

  static const _dashboardDestinations = [
    ..._homeDestinations,
    ('Survey', Icons.assignment_outlined, '/survey'),
    ('Weather', Icons.wb_cloudy_outlined, '/weather'),
    ('Emission', Icons.eco_outlined, '/emission'),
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
