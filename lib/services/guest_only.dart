// lib/auth/guest_only.dart
import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Shows [child] only to logged-out users; logged-in users are redirected.
class GuestOnly extends StatelessWidget {
  const GuestOnly({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // read, not watch: login.dart navigates itself after a successful login,
    // so this must not react to that change and navigate a second time.
    final auth = context.read<AuthService>();
    if (auth.loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        Navigator.pushReplacementNamed(
          context,
          auth.isAdmin ? '/admin-dashboard' : '/dashboard',
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return child;
  }
}