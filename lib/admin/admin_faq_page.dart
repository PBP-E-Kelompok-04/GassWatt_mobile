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
        _errorMessage = 'Gagal memuat data FAQ: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _showFaqFormDialog({Map<String, dynamic>? existingFaq}) async {
    final isEdit = existingFaq != null;
    final questionController = TextEditingController(
      text: existingFaq?['question']?.toString() ?? '',
    );
    final answerController = TextEditingController(
      text: existingFaq?['answer']?.toString() ?? '',
    );
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFF7FBF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          isEdit ? 'Ubah FAQ' : 'Tambah FAQ Baru',
          style: const TextStyle(
            color: Color(0xFF0E452B),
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
                  decoration: InputDecoration(
                    labelText: 'Pertanyaan',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  maxLines: 2,
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Pertanyaan wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: answerController,
                  decoration: InputDecoration(
                    labelText: 'Jawaban',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  maxLines: 4,
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Jawaban wajib diisi'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF5D7568)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1F7D47),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              try {
                if (isEdit) {
                  await _adminService.updateFaq(
                    faqId: existingFaq['id'],
                    question: questionController.text.trim(),
                    answer: answerController.text.trim(),
                    isActive: existingFaq['is_active'] ?? true,
                  );
                } else {
                  await _adminService.createFaq(
                    question: questionController.text.trim(),
                    answer: answerController.text.trim(),
                  );
                }
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext, true);
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyimpan FAQ: $e')),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await _fetchFaqs();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEdit ? 'FAQ berhasil diperbarui' : 'FAQ berhasil ditambahkan',
            ),
          ),
        );
      }
    }
  }

  Future<void> _deleteFaq(dynamic faqId, String question) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFF7FBF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Hapus FAQ',
          style: TextStyle(
            color: Color(0xFF0E452B),
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text('Yakin ingin menghapus pertanyaan "$question"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _adminService.deleteFaq(faqId);
      await _fetchFaqs();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('FAQ berhasil dihapus')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menghapus FAQ: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F5E4),
      appBar: AppBar(
        title: const Text(
          'Kelola FAQ',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF1F7D47),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang Data',
            onPressed: _fetchFaqs,
          ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8F8EA), Color(0xFFC8EBC9)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF1F7D47)),
                )
              : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      Text(_errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _fetchFaqs,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1F7D47),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFF1F7D47),
                  onRefresh: _fetchFaqs,
                  child: ListView(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FBF7),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF073F31)
                                  .withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.question_answer_outlined,
                                  size: 28,
                                  color: Color(0xFF1F7D47),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Daftar FAQ',
                                    style: TextStyle(
                                      color: Color(0xFF0E452B),
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () => _showFaqFormDialog(),
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text('Tambah'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1F7D47),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Tambah, ubah, dan hapus pertanyaan umum.',
                              style: TextStyle(
                                color: Color(0xFF5D7568),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (_faqs.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Text(
                                  'Belum ada FAQ yang terdaftar.',
                                  style: TextStyle(color: Color(0xFF5D7568)),
                                ),
                              )
                            else
                              ..._faqs.map((faq) {
                                final question =
                                    faq['question']?.toString() ?? '-';
                                final answer = faq['answer']?.toString() ?? '-';
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFDCE8E0),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              question,
                                              style: const TextStyle(
                                                color: Color(0xFF0E452B),
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              color: Color(0xFF1F7D47),
                                              size: 20,
                                            ),
                                            tooltip: 'Ubah FAQ',
                                            constraints: const BoxConstraints(),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                            ),
                                            onPressed: () => _showFaqFormDialog(
                                              existingFaq: faq,
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                              size: 20,
                                            ),
                                            tooltip: 'Hapus FAQ',
                                            constraints: const BoxConstraints(),
                                            padding: const EdgeInsets.only(
                                              left: 6,
                                            ),
                                            onPressed: () =>
                                                _deleteFaq(faq['id'], question),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        answer,
                                        style: const TextStyle(
                                          color: Color(0xFF5D7568),
                                          fontSize: 13.5,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
