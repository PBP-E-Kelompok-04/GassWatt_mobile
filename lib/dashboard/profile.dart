import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/api_client.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/services/require_auth.dart';
import 'package:gasswatt_mobile/widgets/search_widget.dart';
import 'package:image_picker/image_picker.dart';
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
  final _picker = ImagePicker();
  bool _isUploadingAvatar = false;
  bool _isDeletingAccount = false;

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

    if (oldPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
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

  // PATCH /users/me/ (pfp)
  Future<void> _pickAndUploadAvatar() async {
    if (_isUploadingAvatar) return;

    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    setState(() => _isUploadingAvatar = true);
    final auth = context.read<AuthState>();

    try {
      final bytes = await picked.readAsBytes();
      final newUrl = await auth.updateAvatar(bytes, picked.name);
      if (!mounted) return;

      if (newUrl != null && newUrl.isNotEmpty) {
        setState(() {
          _avatarUrl = Uri.parse(auth.apiBaseUrl).resolve(newUrl).toString();
        });
      }
      _showMessage('Foto profil berhasil diubah.');
    } catch (e) {
      _showMessage(_errorMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  // DELETE /users/me/
  Future<void> _confirmAndDeleteAccount() async {
    if (_isDeletingAccount) return;

    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );

    if (password == null || !mounted) return;
    if (password.isEmpty) {
      _showMessage('Password wajib diisi untuk menghapus akun.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isDeletingAccount = true);

    try {
      await context.read<AuthState>().deleteAccount(password);
    } catch (e) {
      _showMessage(_errorMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isDeletingAccount = false);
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
      drawer: const LeftDrawer(),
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
              GestureDetector(
                onTap: _isUploadingAvatar ? null : _pickAndUploadAvatar,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xFF073F31),
                      backgroundImage: _avatarUrl == null
                          ? null
                          : NetworkImage(_avatarUrl!),
                      child: _isUploadingAvatar
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : (_avatarUrl == null
                                ? const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 32,
                                  )
                                : null),
                    ),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFF133C2B),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ],
                ),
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
        const SizedBox(height: 12),

        // Delete Account Card
        Card(
          color: const Color(0xFFFFF5F5),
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
                const Text(
                  'Hapus Akun',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Menghapus akun akan menghapus seluruh riwayat survei dan profil Anda secara permanen.',
                  style: TextStyle(color: Color(0xFF7D5A5A), fontSize: 14),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: _isDeletingAccount
                      ? null
                      : _confirmAndDeleteAccount,
                  child: _isDeletingAccount
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Hapus Akun'),
                ),
              ],
            ),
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
      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF073F31)),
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

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Hapus Akun?',
        style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tindakan ini permanen dan semua data emisi Anda akan dihapus. Masukkan password untuk konfirmasi:',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(context, _passwordController.text),
          child: const Text('Hapus Permanen'),
        ),
      ],
    );
  }
}
