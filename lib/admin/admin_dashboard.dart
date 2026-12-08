import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/admin_service.dart';
import 'package:gasswatt_mobile/widgets/infocard.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

class AdminDashboardPage extends StatefulWidget {
  /// Opsional: kirim token langsung jika sudah tersedia dari state auth tim
  final String? authToken;

  const AdminDashboardPage({super.key, this.authToken});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late AdminService _adminService;

  bool _isLoading = true;
  String? _errorMessage;
  int? _errorStatusCode;
  String _searchQuery = '';

  // Data Ringkasan Dashboard
  int _totalUsers = 0;
  int _activeUsers = 0;
  int _totalActiveFaq = 0;
  double _totalEmissionKg = 0.0;

  // Data List Pengguna & FAQ
  List<JsonMap> _users = [];
  List<JsonMap> _faqs = [];

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthState>();
    final token = widget.authToken ?? authState.token;
    _adminService = AdminService(token: token);
    _fetchAllAdminData();
  }

  Future<void> _fetchAllAdminData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _errorStatusCode = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        _adminService.getDashboardSummary(),
        _adminService.getUsers(),
        _adminService.getFaqs(),
      ]);

      final dashboardRes = results[0] as JsonMap;
      final usersRes = results[1] as List<JsonMap>;
      final faqRes = results[2] as List<JsonMap>;

      if (!mounted) return;

      setState(() {
        _totalUsers = dashboardRes['total_users'] ?? 0;
        _activeUsers = dashboardRes['active_users'] ?? 0;
        _totalActiveFaq = dashboardRes['total_active_faq'] ?? 0;
        _totalEmissionKg = (dashboardRes['total_emission_kg'] ?? 0).toDouble();

        _users = usersRes;
        _faqs = faqRes;
        _isLoading = false;
      });
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _errorStatusCode = e.statusCode;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal terhubung ke server: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteUser(int userId, String username) async {
    final confirmed = await _showConfirmDialog(
      title: 'Hapus Pengguna',
      content:
          'Yakin ingin menghapus akun "$username"? Tindakan ini tidak dapat dibatalkan.',
    );
    if (!confirmed || !mounted) return;

    try {
      await _adminService.deleteUser(userId);
      if (!mounted) return;
      _showSnackBar('Pengguna "$username" berhasil dihapus.');
      _fetchAllAdminData();
    } on AdminApiException catch (e) {
      _showSnackBar(e.message, isError: true);
    } catch (e) {
      _showSnackBar('Terjadi kesalahan: $e', isError: true);
    }
  }

  Future<void> _showFaqFormDialog({JsonMap? existingFaq}) async {
    final isEdit = existingFaq != null;
    final questionController =
        TextEditingController(text: existingFaq?['question'] ?? '');
    final answerController =
        TextEditingController(text: existingFaq?['answer'] ?? '');
    bool isActive = existingFaq?['is_active'] ?? true;
    bool isSubmitting = false;
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: !isSubmitting,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            isEdit ? 'Edit FAQ' : 'Tambah FAQ Baru',
            style: const TextStyle(
              color: Color(0xFF133C2B),
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: questionController,
                    maxLength: 250,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Pertanyaan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Pertanyaan wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: answerController,
                    maxLength: 250,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Jawaban',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Jawaban wajib diisi';
                      }
                      return null;
                    },
                  ),
                  if (isEdit) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tampilkan di Halaman Publik'),
                      activeThumbColor: const Color(0xFF133C2B),
                      value: isActive,
                      onChanged: isSubmitting
                          ? null
                          : (val) => setDialogState(() => isActive = val),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF133C2B),
                foregroundColor: Colors.white,
              ),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSubmitting = true);

                      try {
                        if (isEdit) {
                          await _adminService.updateFaq(
                            faqId: existingFaq['id'],
                            question: questionController.text.trim(),
                            answer: answerController.text.trim(),
                            isActive: isActive,
                          );
                        } else {
                          await _adminService.createFaq(
                            question: questionController.text.trim(),
                            answer: answerController.text.trim(),
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } on AdminApiException catch (e) {
                        setDialogState(() => isSubmitting = false);
                        _showSnackBar(e.message, isError: true);
                      } catch (e) {
                        setDialogState(() => isSubmitting = false);
                        _showSnackBar('Error: $e', isError: true);
                      }
                    },
              child: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(isEdit ? 'Simpan' : 'Tambah'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      _showSnackBar(
        isEdit ? 'FAQ berhasil diperbarui.' : 'FAQ baru berhasil ditambahkan.',
      );
      _fetchAllAdminData();
    }
  }

  Future<void> _deleteFaq(dynamic faqId, String question) async {
    final confirmed = await _showConfirmDialog(
      title: 'Hapus FAQ',
      content: 'Yakin ingin menghapus FAQ "$question"?',
    );
    if (!confirmed || !mounted) return;

    try {
      await _adminService.deleteFaq(faqId);
      if (!mounted) return;
      _showSnackBar('FAQ berhasil dihapus.');
      _fetchAllAdminData();
    } on AdminApiException catch (e) {
      _showSnackBar(e.message, isError: true);
    } catch (e) {
      _showSnackBar('Terjadi kesalahan: $e', isError: true);
    }
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String content,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF133C2B),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _users.where((u) {
      final username = (u['username'] ?? '').toString().toLowerCase();
      final email = (u['email'] ?? '').toString().toLowerCase();
      return username.contains(_searchQuery) || email.contains(_searchQuery);
    }).toList();

    final filteredFaqs = _faqs.where((f) {
      final q = (f['question'] ?? '').toString().toLowerCase();
      final a = (f['answer'] ?? '').toString().toLowerCase();
      return q.contains(_searchQuery) || a.contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang Data',
            onPressed: _fetchAllAdminData,
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onChanged: (value) {
                setState(() => _searchQuery = value.trim().toLowerCase());
              },
              decoration: InputDecoration(
                hintText: 'Cari pengguna atau FAQ...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF133C2B)),
                filled: true,
                fillColor: const Color(0xFFF9FCF9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF133C2B)),
                    )
                  : _errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.lock_outline,
                                  size: 48, color: Colors.red),
                              const SizedBox(height: 12),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 15),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 12,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: _fetchAllAdminData,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Coba Lagi'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF133C2B),
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                  if (_errorStatusCode == 401)
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        Navigator.pushNamed(context, '/login');
                                      },
                                      icon: const Icon(Icons.login),
                                      label: const Text('Login Admin'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: const Color(0xFF133C2B),
                          onRefresh: _fetchAllAdminData,
                          child: ListView(
                            children: [
                              const Text(
                                'Admin Portal GassWatt',
                                style: TextStyle(
                                  color: Color(0xFF133C2B),
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 16),
                              InfoCard(
                                icon: Icons.people_outline,
                                title: 'Total Pengguna Terdaftar',
                                description:
                                    '$_totalUsers Pengguna ($_activeUsers Aktif)',
                              ),
                              const SizedBox(height: 12),
                              InfoCard(
                                icon: Icons.eco_outlined,
                                title: 'Total Emisi Keseluruhan',
                                description:
                                    '${_totalEmissionKg.toStringAsFixed(2)} kg CO₂e',
                              ),
                              const SizedBox(height: 12),
                              InfoCard(
                                icon: Icons.help_outline,
                                title: 'Total FAQ Aktif',
                                description: '$_totalActiveFaq Pertanyaan',
                              ),
                              const SizedBox(height: 16),
                              // Bagian 1: Kelola Pengguna
                              Card(
                                color: const Color(0xFFF9FCF9),
                                elevation: 0,
                                margin: EdgeInsets.zero,
                                shape: const RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(36)),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.manage_accounts_outlined,
                                              size: 32,
                                              color: Color(0xFF073F31)),
                                          SizedBox(width: 10),
                                          Text(
                                            'Kelola Pengguna',
                                            style: TextStyle(
                                              color: Color(0xFF073F31),
                                              fontSize: 22,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Pantau dan kelola daftar akun pengguna terdaftar.',
                                        style: TextStyle(
                                          color: Color(0xFF7D9689),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      if (filteredUsers.isEmpty)
                                        const Text(
                                            'Tidak ada pengguna ditemukan.')
                                      else
                                        ...filteredUsers.map((user) {
                                          final int userId = user['id'];
                                          final String username =
                                              user['username'] ?? '-';
                                          final bool isAdmin =
                                              user['is_superuser'] == true ||
                                                  user['is_staff'] == true;
                                          final bool isActiveUser =
                                              user['is_active'] ?? true;

                                          return ListTile(
                                            contentPadding: EdgeInsets.zero,
                                            leading: CircleAvatar(
                                              backgroundColor: isAdmin
                                                  ? const Color(0xFF133C2B)
                                                  : const Color(0xFF7D9689),
                                              child: const Icon(Icons.person,
                                                  color: Colors.white),
                                            ),
                                            title: Text(
                                              username,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            subtitle: Text(
                                              '${isAdmin ? "Admin" : "User"} • ${isActiveUser ? "Aktif" : "Nonaktif"}',
                                            ),
                                            trailing: isAdmin
                                                ? null
                                                : IconButton(
                                                    icon: const Icon(
                                                        Icons.delete_outline,
                                                        color: Colors.red),
                                                    tooltip: 'Hapus Pengguna',
                                                    onPressed: () =>
                                                        _deleteUser(
                                                            userId, username),
                                                  ),
                                          );
                                        }),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Bagian 2: Kelola FAQ
                              Card(
                                color: const Color(0xFFF9FCF9),
                                elevation: 0,
                                margin: EdgeInsets.zero,
                                shape: const RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(36)),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Row(
                                            children: [
                                              Icon(
                                                  Icons
                                                      .question_answer_outlined,
                                                  size: 32,
                                                  color: Color(0xFF073F31)),
                                              SizedBox(width: 10),
                                              Text(
                                                'Kelola FAQ',
                                                style: TextStyle(
                                                  color: Color(0xFF073F31),
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ],
                                          ),
                                          ElevatedButton.icon(
                                            onPressed: () =>
                                                _showFaqFormDialog(),
                                            icon:
                                                const Icon(Icons.add, size: 18),
                                            label: const Text('Tambah'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFF133C2B),
                                              foregroundColor: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Tambah, ubah, dan hapus pertanyaan umum (maks. 250 karakter).',
                                        style: TextStyle(
                                          color: Color(0xFF7D9689),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      if (filteredFaqs.isEmpty)
                                        const Text('Belum ada data FAQ.')
                                      else
                                        ...filteredFaqs.map((faq) {
                                          final dynamic faqId = faq['id'];
                                          final String question =
                                              faq['question'] ?? '';
                                          final String answer =
                                              faq['answer'] ?? '';
                                          final bool active =
                                              faq['is_active'] ?? true;

                                          return ListTile(
                                            contentPadding: EdgeInsets.zero,
                                            title: Text(
                                              question,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            subtitle: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(answer),
                                                if (!active)
                                                  const Text(
                                                    '(Nonaktif)',
                                                    style: TextStyle(
                                                      color: Colors.orange,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(
                                                      Icons.edit_outlined,
                                                      color: Color(0xFF073F31)),
                                                  tooltip: 'Edit FAQ',
                                                  onPressed: () =>
                                                      _showFaqFormDialog(
                                                          existingFaq: faq),
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                      Icons.delete_outline,
                                                      color: Colors.red),
                                                  tooltip: 'Hapus FAQ',
                                                  onPressed: () => _deleteFaq(
                                                      faqId, question),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),
                                    ],
                                  ),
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