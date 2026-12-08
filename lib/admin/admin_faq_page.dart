import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/admin_service.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class AdminFaqPage extends StatefulWidget {
  final String? authToken;

  const AdminFaqPage({super.key, this.authToken});

  @override
  State<AdminFaqPage> createState() => _AdminFaqPageState();
}

class _AdminFaqPageState extends State<AdminFaqPage> {
  late AdminService _adminService;

  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  List<JsonMap> _faqs = [];

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthState>();
    final token = widget.authToken ?? authState.token;
    _adminService = AdminService(token: token);
    _fetchFaqs();
  }

  Future<void> _fetchFaqs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final faqRes = await _adminService.getFaqs();
      if (!mounted) return;
      setState(() {
        _faqs = faqRes;
        _isLoading = false;
      });
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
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
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Pertanyaan wajib diisi'
                        : null,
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
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Jawaban wajib diisi'
                        : null,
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
      _fetchFaqs();
    }
  }

  Future<void> _deleteFaq(dynamic faqId, String question) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus FAQ',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Yakin ingin menghapus FAQ "$question"?'),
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
    if (confirmed != true || !mounted) return;

    try {
      await _adminService.deleteFaq(faqId);
      if (!mounted) return;
      _showSnackBar('FAQ berhasil dihapus.');
      _fetchFaqs();
    } on AdminApiException catch (e) {
      _showSnackBar(e.message, isError: true);
    } catch (e) {
      _showSnackBar('Terjadi kesalahan: $e', isError: true);
    }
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
    final filteredFaqs = _faqs.where((f) {
      final q = (f['question'] ?? '').toString().toLowerCase();
      final a = (f['answer'] ?? '').toString().toLowerCase();
      return q.contains(_searchQuery) || a.contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola FAQ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang Data',
            onPressed: _fetchFaqs,
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onChanged: (value) =>
                  setState(() => _searchQuery = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Cari pertanyaan atau jawaban FAQ...',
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
                              const Icon(Icons.error_outline,
                                  size: 48, color: Colors.red),
                              const SizedBox(height: 12),
                              Text(_errorMessage!, textAlign: TextAlign.center),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _fetchFaqs,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Coba Lagi'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF133C2B),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: const Color(0xFF133C2B),
                          onRefresh: _fetchFaqs,
                          child: ListView(
                            children: [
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
                                                'Daftar FAQ',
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