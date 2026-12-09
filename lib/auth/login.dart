import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';
import 'package:gasswatt_mobile/services/api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';

const String _userDashboardRoute = '/dashboard';
const String _adminDashboardRoute = '/admin-dashboard';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _generalError;
  Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login(AuthState auth) async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _generalError = null;
        _fieldErrors = {
          if (username.isEmpty)
            'identifier': 'Username atau email wajib diisi.',
          if (password.isEmpty) 'password': 'Password wajib diisi.',
        };
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _generalError = null;
      _fieldErrors = {};
    });

    try {
      await auth.login(username, password);
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Selamat datang, ${auth.username ?? username}!'),
          ),
        );

      // Clear the stack so Back doesn't return to the login page.
      Navigator.pushNamedAndRemoveUntil(
        context,
        auth.isAdmin ? _adminDashboardRoute : _userDashboardRoute,
        (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _fieldErrors = e.fieldErrors;
        _generalError = e.fieldErrors.isEmpty ? e.message : null;
      });
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');
      if (!mounted) return;
      setState(() => _generalError = 'Tidak dapat terhubung ke server.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      drawer: const LeftDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Selamat datang kembali',
              style: TextStyle(
                color: Color(0xFF133C2B),
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Masuk untuk melihat jejak karbonmu hari ini',
              style: TextStyle(
                color: Color(0xFF7D9689),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              color: const Color(0xFFF9FCF9),
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(36)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_generalError != null) ...[
                      Text(
                        _generalError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _usernameController,
                      enabled: !_isLoading,
                      decoration: InputDecoration(
                        labelText: 'Username atau Email',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['identifier'],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      enabled: !_isLoading,
                      obscureText: true,
                      onSubmitted: (_) => _login(auth),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['password'],
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF073F31),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _isLoading ? null : () => _login(auth),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Masuk'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.pushReplacementNamed(
                              context,
                              '/register',
                            ),
                      child: const Text(
                        'Belum punya akun? Daftar di sini',
                        style: TextStyle(color: Color(0xFF073F31)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
