import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Shows [child] only to logged-in users (and admins, if [adminOnly]).
class RequireAuth extends StatelessWidget {
  const RequireAuth({super.key, required this.child, this.adminOnly = false});
  final Widget child;
  final bool adminOnly;

  @override
  Widget build(BuildContext context) {
    // watch: logout or a 401 (handleUnauthorized) should kick the user out.
    final auth = context.watch<AuthState>();

    String? redirect;
    if (!auth.isLoggedIn) {
      redirect = '/login';
    } else if (adminOnly && !auth.isAdmin) {
      redirect = '/dashboard';
    }

    if (redirect != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, redirect!, (r) => false);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return child;
  }
}
