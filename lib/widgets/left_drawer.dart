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

  Widget _buildNavTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String routeName,
    required String? currentRoute,
    required bool isAdmin,
  }) {
    final isSelected = currentRoute == routeName;
    final activeColor = isAdmin ? const Color(0xFF1F7D47) : Colors.indigo;
    final activeBgColor = isAdmin
        ? const Color(0xFFC8EBC9).withValues(alpha: 0.45)
        : Colors.indigo.withValues(alpha: 0.12);

    return ListTile(
      selected: isSelected,
      selectedColor: activeColor,
      selectedTileColor: activeBgColor,
      tileColor: Colors.transparent,
      hoverColor: activeColor.withValues(alpha: 0.08),
      leading: Icon(
        icon,
        color: isSelected ? activeColor : const Color(0xFF2B3A33),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? activeColor : const Color(0xFF2B3A33),
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      onTap: () {
        Navigator.pop(context); // tutup drawer dulu
        if (isSelected) return; // jangan reload halaman yang sama
        Navigator.pushReplacementNamed(context, routeName);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final currentRoute = ModalRoute.of(context)?.settings.name;

    final destinations = !auth.isLoggedIn
        ? _guestDestinations
        : (auth.isAdmin ? _adminDestinations : _userDestinations);
    return Drawer(
      backgroundColor: const Color(0xFFF7FBF7),
      child: ListView(
        children: [
          if (auth.isLoggedIn)
            DrawerHeader(
              decoration: BoxDecoration(
                color: auth.isAdmin
                    ? const Color(0xFF133C2B)
                    : const Color(0xFF073F31),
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
                          Text(
                            auth.isAdmin
                                ? 'Admin Portal • Lihat Profil'
                                : 'Lihat Profil',
                            style: const TextStyle(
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
            DrawerHeader(
              decoration: BoxDecoration(
                color: auth.isAdmin ? const Color(0xFF133C2B) : Colors.indigo,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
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
            _buildNavTile(
              context: context,
              icon: icon,
              title: title,
              routeName: route,
              currentRoute: currentRoute,
              isAdmin: auth.isAdmin,
            ),
          if (auth.isLoggedIn) ...[
            const Divider(),
            ListTile(
              tileColor: Colors.transparent,
              focusColor: Colors.transparent,
              hoverColor: const Color(0xFF1F7D47).withValues(alpha: 0.08),
              autofocus: false,
              leading: const Icon(Icons.logout, color: Color(0xFF2B3A33)),
              title: const Text(
                'Logout',
                style: TextStyle(
                  color: Color(0xFF2B3A33),
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () => _logout(context, auth),
            ),
          ],
        ],
      ),
    );
  }
}
