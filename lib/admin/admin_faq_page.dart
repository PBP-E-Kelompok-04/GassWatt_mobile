import 'package:flutter/material.dart';
import 'package:gasswatt_mobile/services/admin_service.dart';
import 'package:gasswatt_mobile/services/auth_state.dart';
import 'package:gasswatt_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class AdminFaqPage extends StatefulWidget {
  final String? authToken;
  final AdminService? adminService;

  const AdminFaqPage({super.key, this.authToken, this.adminService});

  @override
  State<AdminFaqPage> createState() => _AdminFaqPageState();
}

class _AdminFaqPageState extends State<AdminFaqPage> {
  late AdminService _adminService;

  bool _isLoading = true;
  String? _errorMessage;
  List<JsonMap> _faqs = [];
  final Set<dynamic> _expandedIds = {};

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthState>();
    final token = widget.authToken ?? authState.token;
    _adminService = widget.adminService ?? AdminService(token: token);
    _fetchFaqs();
  }

  Future<void> _fetchFaqs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final faqsRes = await _adminService.getFaqs();
      if (!mounted) return;
      setState(() {
        _faqs = faqsRes;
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
        _errorMessage = 'Gagal memuat daftar FAQ: $e';
        _isLoading = false;
      });
    }
  }

  void _toggleExpand(dynamic faqId) {
    setState(() {
      if (_expandedIds.contains(faqId)) {
        _expandedIds.remove(faqId);
      } else {
        _expandedIds.add(faqId);
      }
    });
  }

  Future<void> _showFaqDialog({JsonMap? existingFaq}) async {
    final isEdit = existingFaq != null;
    final questionController = TextEditingController(
      text: isEdit ? (existingFaq['question'] ?? '').toString() : '',
    );
    final answerController = TextEditingController(
      text: isEdit ? (existingFaq['answer'] ?? '').toString() : '',
    );
    bool isActive = isEdit ? (existingFaq['is_active'] ?? true) : true;
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFF7FBF7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: Text(
            isEdit ? 'Edit FAQ' : 'Tambah FAQ Baru',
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
                  if (isEdit) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: const Color(0xFF1F7D47),
                      title: const Text(
                        'Tampilkan di Halaman FAQ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: isActive,
                      onChanged: (val) => setDialogState(() => isActive = val),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving
                  ? null
                  : () => Navigator.pop(dialogContext, false),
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
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSaving = true);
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
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } on AdminApiException catch (e) {
                        setDialogState(() => isSaving = false);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context)
                              .showSnackBar(SnackBar(content: Text(e.message)));
                        }
                      } catch (e) {
                        setDialogState(() => isSaving = false);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(content: Text('Gagal menyimpan FAQ: $e')),
                          );
                        }
                      }
                    },
              child: Text(isSaving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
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
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF5D7568)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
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
      _expandedIds.remove(faqId);
      await _fetchFaqs();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('FAQ berhasil dihapus')));
      }
    } on AdminApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Gagal menghapus FAQ: $e')));
      }
    }
  }

  Widget _buildFaqAccordionItem(JsonMap faq, int index) {
    final dynamic faqId = faq['id'] ?? index;
    final String question = (faq['question'] ?? '-').toString();
    final String answer = (faq['answer'] ?? '-').toString();
    final bool isExpanded = _expandedIds.contains(faqId);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF073F31).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _toggleExpand(faqId),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        question,
                        style: const TextStyle(
                          color: Color(0xFF073F31),
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Color(0xFF344940),
                        size: 20,
                      ),
                      tooltip: 'Edit FAQ',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _showFaqDialog(existingFaq: faq),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFF344940),
                        size: 20,
                      ),
                      tooltip: 'Hapus FAQ',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _deleteFaq(faqId, question),
                    ),
                    IconButton(
                      icon: Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: const Color(0xFF073F31),
                        size: 22,
                      ),
                      tooltip: isExpanded ? 'Tutup Jawaban' : 'Lihat Jawaban',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _toggleExpand(faqId),
                    ),
                  ],
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 12, right: 12),
                    child: Text(
                      answer,
                      style: const TextStyle(
                        color: Color(0xFF5D7568),
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 200),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F3DE),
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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF3F8EE), Color(0xFFE3F1D8), Color(0xFFD6EAC8)],
            stops: [0.0, 0.55, 1.0],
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
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FBF7),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF073F31)
                                  .withValues(alpha: 0.05),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth > 680;
                                const headerText = Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Kelola FAQ',
                                      style: TextStyle(
                                        color: Color(0xFF073F31),
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Tambah, edit, atau hapus daftar FAQ yang tampil di halaman FAQ.',
                                      style: TextStyle(
                                        color: Color(0xFF5D7568),
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                );

                                final viewFaqPageButton = OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/faq');
                                  },
                                  icon: const Icon(
                                    Icons.visibility_outlined,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Lihat Halaman FAQ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF073F31),
                                    side: const BorderSide(
                                      color: Color(0xFF073F31),
                                      width: 1.3,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                );

                                final addButton = ElevatedButton.icon(
                                  onPressed: () => _showFaqDialog(),
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text(
                                    'Tambah FAQ Baru',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF066E3E),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                );

                                final actionButtons = Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [viewFaqPageButton, addButton],
                                );

                                if (isWide) {
                                  return Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      const Expanded(child: headerText),
                                      const SizedBox(width: 16),
                                      actionButtons,
                                    ],
                                  );
                                }

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    headerText,
                                    const SizedBox(height: 14),
                                    actionButtons,
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                            if (_faqs.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 28),
                                child: Center(
                                  child: Text(
                                    'Belum ada FAQ. Klik "+ Tambah FAQ Baru" untuk membuat.',
                                    style: TextStyle(
                                      color: Color(0xFF7D9689),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ...List.generate(
                                _faqs.length,
                                (i) => _buildFaqAccordionItem(_faqs[i], i),
                              ),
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
