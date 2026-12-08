import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/services/require_auth.dart';
import 'package:gasswatt_mobile/widgets/search_widget.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const RequireAuth(child: _ProfileView());
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _usernameController = TextEditingController();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _username = '';
  String _email = '';
  String? _avatarUrl;

  bool _isLoading = true;
  String? _loadError;
  bool _isSavingUsername = false;
  bool _isSavingPassword = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ---------- API ----------

  String _errorMessage(Object error) {
    if (error is ApiException) {
      final fields = error.fieldErrors.values;
      return fields.isEmpty ? error.message : fields.join('\n');
    }
    return 'Tidak dapat terhubung ke server.';
  }

  // GET /users/me/
  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    final auth = context.read<AuthState>();
    try {
      final user = await auth.fetchProfile();
      final pfp = user['pfp']?.toString();
      if (!mounted) return;
      setState(() {
        _username = user['username']?.toString() ?? '';
        _email = user['email']?.toString() ?? '';
        _avatarUrl = (pfp == null || pfp.isEmpty)
            ? null
            : Uri.parse(auth.apiBaseUrl).resolve(pfp).toString();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = _errorMessage(e);
        _isLoading = false;
      });
    }
  }

  // PATCH /users/me/
  Future<void> _saveUsername() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      _showMessage('Username baru tidak boleh kosong.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSavingUsername = true);

    final auth = context.read<AuthState>();
    try {
      await auth.updateUsername(username);
      if (!mounted) return;
      setState(() => _username = auth.username ?? username);
      _usernameController.clear();
      _showMessage('Username berhasil diubah.');
    } catch (e) {
      _showMessage(_errorMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isSavingUsername = false);
    }
  }

  // PUT /users/me/password/
  Future<void> _updatePassword() async {
    final oldPassword = _oldPasswordController.text;
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (oldPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      _showMessage('Semua kolom password wajib diisi.', isError: true);
      return;
    }
    if (newPassword != confirmPassword) {
      _showMessage('Konfirmasi password tidak cocok.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSavingPassword = true);

    try {
      await context.read<AuthState>().changePassword(
            oldPassword,
            newPassword,
            confirmPassword,
          );

      if (!mounted) return;
      _oldPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      _showMessage('Password berhasil diubah.');
    } catch (e) {
      _showMessage(_errorMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isSavingPassword = false);
    }
  }

  // ---------- UI ----------

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : const Color(0xFF073F31),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      drawer: const LeftDrawer(showFeatures: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SearchWidget(),
            const SizedBox(height: 16),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loadError!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loadProfile,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    return ListView(
      children: [
        const Text(
          'Profil Pengguna',
          style: TextStyle(
            color: Color(0xFF133C2B),
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),

        // User Info Card
        _buildCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0xFF073F31),
                backgroundImage:
                    _avatarUrl == null ? null : NetworkImage(_avatarUrl!),
                child: _avatarUrl == null
                    ? const Icon(Icons.person, color: Colors.white, size: 32)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _username,
                      style: const TextStyle(
                        color: Color(0xFF073F31),
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _email,
                      style: const TextStyle(
                        color: Color(0xFF7D9689),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Edit Username Card
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCardTitle('Ubah Username'),
              const SizedBox(height: 12),
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username Baru',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              _buildButton(
                label: 'Simpan',
                isBusy: _isSavingUsername,
                onPressed: _saveUsername,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Change Password Card
        _buildCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCardTitle('Ganti Password'),
              const SizedBox(height: 12),
              _buildPasswordField(_oldPasswordController, 'Password Lama'),
              const SizedBox(height: 12),
              _buildPasswordField(_newPasswordController, 'Password Baru'),
              const SizedBox(height: 12),
              _buildPasswordField(
                _confirmPasswordController,
                'Konfirmasi Password Baru',
              ),
              const SizedBox(height: 12),
              _buildButton(
                label: 'Update Password',
                isBusy: _isSavingPassword,
                onPressed: _updatePassword,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
    return Card(
      color: const Color(0xFFF9FCF9),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(36)),
      ),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    );
  }

  Widget _buildCardTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF073F31),
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required bool isBusy,
    required VoidCallback onPressed,
  }) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF073F31),
      ),
      onPressed: isBusy ? null : onPressed,
      child: isBusy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    );
  }
}