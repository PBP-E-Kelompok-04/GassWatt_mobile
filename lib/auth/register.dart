import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/config.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:provider/provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _password1Controller = TextEditingController();
  final _password2Controller = TextEditingController();

  bool _isLoading = false;
  String? _generalError;
  Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _password1Controller.dispose();
    _password2Controller.dispose();
    super.dispose();
  }

  // DRF returns errors as {"field": ["msg", ...]}; flatten to first message.
  Map<String, String> _parseErrors(dynamic errors) {
    final result = <String, String>{};
    if (errors is Map) {
      errors.forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          result[key.toString()] = value.first.toString();
        } else if (value != null) {
          result[key.toString()] = value.toString();
        }
      });
    }
    return result;
  }

  Future<void> _register(CookieRequest request) async {
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password1 = _password1Controller.text;
    final password2 = _password2Controller.text;

    // Client-side checks (server still validates everything).
    final local = <String, String>{
      if (username.isEmpty) 'username': 'Username wajib diisi.',
      if (email.isEmpty) 'email': 'Email wajib diisi.',
      if (password1.isEmpty) 'password': 'Password wajib diisi.',
      if (password1.isNotEmpty && password1 != password2)
        'confirm_password': 'Konfirmasi password tidak sama.',
    };
    if (local.isNotEmpty) {
      setState(() {
        _generalError = null;
        _fieldErrors = local;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _generalError = null;
      _fieldErrors = {};
    });

    try {
      final response = await request.postJson(
        '$apiUrl/users/',
        jsonEncode({
          'username': username,
          'email': email,
          'password': password1,
          'confirm_password': password2,
        }),
      );
      if (!mounted) return;

      if (response is Map && response['ok'] == true) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(
              response['message']?.toString() ??
                  'Akun telah dibuat. Anda bisa login.',
            ),
          ));
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      final errors = response is Map ? _parseErrors(response['errors']) : {};
      setState(() {
        _fieldErrors = {
          for (final e in errors.entries)
            if (e.key != 'non_field_errors' && e.key != '__all__')
              e.key: e.value,
        };
        _generalError = errors['non_field_errors'] ??
            errors['__all__'] ??
            (response is Map ? response['detail']?.toString() : null) ??
            (_fieldErrors.isEmpty ? 'Pendaftaran gagal. Coba lagi.' : null);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _generalError = 'Tidak dapat terhubung ke server.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CookieRequest>();

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      drawer: const LeftDrawer(showFeatures: false),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Buat akun baru',
              style: TextStyle(
                color: Color(0xFF133C2B),
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Daftar untuk mulai mencatat kebiasaan ramah lingkunganmu',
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
                        labelText: 'Username',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['username'],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      enabled: !_isLoading,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['email'],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password1Controller,
                      enabled: !_isLoading,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['password'],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password2Controller,
                      enabled: !_isLoading,
                      obscureText: true,
                      onSubmitted: (_) => _register(request),
                      decoration: InputDecoration(
                        labelText: 'Konfirmasi Password',
                        border: const OutlineInputBorder(),
                        errorText: _fieldErrors['confirm_password'],
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF073F31),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _isLoading ? null : () => _register(request),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Daftar'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () =>
                              Navigator.pushReplacementNamed(context, '/login'),
                      child: const Text(
                        'Sudah punya akun? Masuk di sini',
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